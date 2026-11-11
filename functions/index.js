const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");

initializeApp();
const db = getFirestore();

exports.completeQuest = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in before completing the quest.");
  }

  const progressRef = db.doc(`users/${request.auth.uid}/progress/today`);
  const result = await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(progressRef);
    if (snapshot.exists && snapshot.data().completed === true) {
      return { alreadyCompleted: true, points: snapshot.data().points ?? 10, badgeId: snapshot.data().badgeId ?? "first-quest" };
    }

    const reward = {
      completed: true,
      points: 10,
      badgeId: "first-quest",
      completedAt: FieldValue.serverTimestamp()
    };
    transaction.set(progressRef, reward, { merge: true });
    return { alreadyCompleted: false, points: 10, badgeId: "first-quest" };
  });

  return result;
});

exports.askQuestCoach = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in before asking the Quest Coach.");
  }

  const question = typeof request.data?.question === "string" ? request.data.question.trim() : "";
  if (!question || question.length > 300) {
    throw new HttpsError("invalid-argument", "Ask a non-blank question of 300 characters or fewer.");
  }

  const challengeSnapshot = await db.doc("challenges/today").get();
  if (!challengeSnapshot.exists) {
    throw new HttpsError("failed-precondition", "Today's challenge is not available.");
  }

  const progressSnapshot = await db.doc(`users/${request.auth.uid}/progress/today`).get();
  const challenge = challengeSnapshot.data();
  const progress = progressSnapshot.exists ? progressSnapshot.data() : {};

  return {
    reply: `Hint: focus on the core idea in "${challenge.title}". Break the prompt into one small step, then verify your result before completing it.`,
    groundedIn: {
      challengeId: "today",
      completed: progress.completed === true
    }
  };
});
