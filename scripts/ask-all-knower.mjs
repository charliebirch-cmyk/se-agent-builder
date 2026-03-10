#!/usr/bin/env node

/**
 * Ask the All Knower Agent workforce a question and poll for the answer.
 *
 * Usage:
 *   node scripts/ask-all-knower.mjs "your question here"
 *   node scripts/ask-all-knower.mjs --poll-interval 10 "your question here"
 */

const WORKFORCE_ID = "07df4c85-4a48-461b-a80e-f56100e0b260";
const PROJECT = "3b522e7f0edc-43a9-9261-ec7417b8bb85";
const API_KEY = "sk-Zjg2ZTk3NDItOTJlYi00OGFmLWFhMzItMzI2NTMzNjVhNWU5";
const REGION = "f1db6c";
const BASE_URL = `https://api-${REGION}.stack.tryrelevance.com/latest`;

const AUTH_HEADER = `${PROJECT}:${API_KEY}`;

// Parse args
let pollInterval = 5; // seconds
const args = process.argv.slice(2);
const filteredArgs = [];
for (let i = 0; i < args.length; i++) {
  if (args[i] === "--poll-interval" && args[i + 1]) {
    pollInterval = parseInt(args[i + 1], 10);
    i++;
  } else {
    filteredArgs.push(args[i]);
  }
}

const question = filteredArgs.join(" ");
if (!question) {
  console.error("Usage: node scripts/ask-all-knower.mjs \"your question here\"");
  process.exit(1);
}

async function triggerWorkforce(message) {
  const res = await fetch(`${BASE_URL}/workforce/trigger`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: AUTH_HEADER,
    },
    body: JSON.stringify({
      workforce_id: WORKFORCE_ID,
      trigger: {
        message: { role: "user", content: message },
      },
    }),
  });

  if (!res.ok) {
    const text = await res.text();
    throw new Error(`Trigger failed (${res.status}): ${text}`);
  }

  return res.json();
}

async function getTaskMessages(taskId) {
  const res = await fetch(
    `${BASE_URL}/workforce/items/${WORKFORCE_ID}/tasks/${taskId}/messages`,
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: AUTH_HEADER,
      },
      body: JSON.stringify({ page_size: 100, debug: true }),
    }
  );

  if (!res.ok) {
    const text = await res.text();
    throw new Error(`Poll failed (${res.status}): ${text}`);
  }

  return res.json();
}

function extractFinalMessage(response) {
  const results = response.results || [];
  const agentMessages = [];

  for (const item of results) {
    const content = item.content || {};
    if (content.type === "agent-message" && content.text) {
      agentMessages.push({
        agent_name: content.agent_details?.name || "Unknown",
        text: content.text,
      });
    }
  }

  return agentMessages.length > 0 ? agentMessages[0] : null;
}

function sleep(seconds) {
  return new Promise((resolve) => setTimeout(resolve, seconds * 1000));
}

async function main() {
  console.log(`\n🔮 Asking All Knower Agent: "${question}"\n`);

  // Trigger
  const triggerResult = await triggerWorkforce(question);
  const taskId = triggerResult.task_id || triggerResult.workforce_task_id;

  if (!taskId) {
    console.error("No task_id returned:", JSON.stringify(triggerResult, null, 2));
    process.exit(1);
  }

  console.log(`✅ Workforce triggered (task: ${taskId})`);
  console.log(`⏳ Polling every ${pollInterval}s for response...\n`);

  // Poll
  let attempts = 0;
  const maxAttempts = 120; // 10 minutes at 5s intervals

  while (attempts < maxAttempts) {
    attempts++;
    await sleep(pollInterval);

    const response = await getTaskMessages(taskId);
    const state = response.workforce_state;

    process.stdout.write(`  [${attempts}] state: ${state}\r`);

    if (state === "completed" || state === "errored-pending-approval" || state === "escalated") {
      console.log(`\n\n📋 Workforce finished (state: ${state})\n`);

      const finalMsg = extractFinalMessage(response);
      if (finalMsg) {
        console.log(`🤖 ${finalMsg.agent_name}:\n`);
        console.log(finalMsg.text);
      } else {
        console.log("No agent message found in response.");
      }

      console.log("");
      return;
    }

    if (state === "pending-approval") {
      console.log(`\n\n⚠️  Workforce is waiting for approval. Check the Relevance AI UI.\n`);
      return;
    }
  }

  console.log(`\n\n⏰ Timed out after ${maxAttempts * pollInterval}s. Check task ${taskId} in the UI.\n`);
}

main().catch((err) => {
  console.error("Error:", err.message);
  process.exit(1);
});
