const assert = require("node:assert/strict");
const { after, before, test } = require("node:test");
const { assertFails, assertSucceeds, initializeTestEnvironment } = require("@firebase/rules-unit-testing");

let testEnvironment;

before(async () => {
  testEnvironment = await initializeTestEnvironment({
    projectId: "cloud-quest-graduate-test",
    firestore: {
      host: "127.0.0.1",
      port: 8080
    }
  });
});

after(async () => {
  await testEnvironment.cleanup();
});

test("authenticated learners can read but cannot write reward progress", async () => {
  const userContext = testEnvironment.authenticatedContext("learner-1");
  const firestore = userContext.firestore();
  const challenge = firestore.doc("challenges/today");
  const progress = firestore.doc("users/learner-1/progress/today");

  await assertSucceeds(challenge.get());
  await assertFails(progress.set({ completed: true, points: 999 }));
  assert.ok(progress.path.includes("learner-1"));
});
