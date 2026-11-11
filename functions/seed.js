const { initializeApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");

initializeApp({ projectId: process.env.GCLOUD_PROJECT || "cloud-quest-graduate-test" });

async function seed() {
  await getFirestore().doc("challenges/today").set({
    title: "Trace a trusted request",
    prompt: "Describe how a signed-in learner request moves from the browser to a trusted Firebase Function.",
    difficulty: "graduate"
  });
  console.log("Seeded challenges/today.");
}

seed().catch((error) => {
  console.error("Challenge seeding failed.", error);
  process.exitCode = 1;
});
