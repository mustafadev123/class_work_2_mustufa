import {
  createUserWithEmailAndPassword,
  onAuthStateChanged,
  signInWithEmailAndPassword,
  signOut
} from "firebase/auth";
import { doc, getDoc } from "firebase/firestore";
import { auth, db } from "./firebase";
import "./style.css";

document.querySelector("#app").innerHTML = `
  <section class="shell">
    <header class="hero">
      <p class="eyebrow">Firebase Cloud Quest</p>
      <h1>Build your cloud confidence.</h1>
      <p class="hero-copy">A focused learner journey powered by Authentication, Firestore, Functions, and a supervised Quest Coach.</p>
    </header>
    <section id="auth-panel" class="card">
      <h2>Enter the quest</h2>
      <p>Sign in to read today's challenge and your private progress.</p>
      <form id="auth-form" class="stack">
        <label>Email <input id="email" type="email" autocomplete="email" required /></label>
        <label>Password <input id="password" type="password" autocomplete="current-password" minlength="6" required /></label>
        <div class="actions">
          <button type="submit">Sign in</button>
          <button id="register" type="button" class="secondary">Create account</button>
        </div>
      </form>
      <p id="auth-status" class="status" role="status"></p>
    </section>
    <section id="quest-panel" class="card hidden" aria-live="polite">
      <div class="section-heading">
        <div>
          <p class="eyebrow dark">Today's quest</p>
          <h2 id="challenge-title">Loading challenge…</h2>
        </div>
        <button id="sign-out" class="secondary">Sign out</button>
      </div>
      <p id="challenge-prompt"></p>
      <div class="progress-box">
        <strong>Your progress</strong>
        <span id="progress-status">Loading progress…</span>
      </div>
      <p id="quest-status" class="status" role="status"></p>
    </section>
  </section>
`;

const authPanel = document.querySelector("#auth-panel");
const questPanel = document.querySelector("#quest-panel");
const authStatus = document.querySelector("#auth-status");
const questStatus = document.querySelector("#quest-status");
const authForm = document.querySelector("#auth-form");
const registerButton = document.querySelector("#register");

function showAuthError(error) {
  const messages = {
    "auth/invalid-credential": "The email or password is not correct.",
    "auth/email-already-in-use": "That email already has an account.",
    "auth/weak-password": "Choose a password with at least six characters."
  };
  authStatus.textContent = messages[error.code] || "Authentication failed. Try again.";
}

async function loadQuest(user) {
  questStatus.textContent = "Loading your quest…";
  try {
    const [challengeSnapshot, progressSnapshot] = await Promise.all([
      getDoc(doc(db, "challenges", "today")),
      getDoc(doc(db, "users", user.uid, "progress", "today"))
    ]);

    if (!challengeSnapshot.exists()) {
      throw new Error("Today's challenge is not available.");
    }

    const challenge = challengeSnapshot.data();
    const progress = progressSnapshot.exists() ? progressSnapshot.data() : {};
    document.querySelector("#challenge-title").textContent = challenge.title;
    document.querySelector("#challenge-prompt").textContent = challenge.prompt;
    document.querySelector("#progress-status").textContent = progress.completed
      ? `Completed · ${progress.points || 0} points · ${progress.badgeId || "badge earned"}`
      : "Not completed yet";
    questStatus.textContent = "";
  } catch (error) {
    console.error("Quest loading failed.", error);
    questStatus.textContent = "We could not load the quest. Check your Firebase connection.";
  }
}

authForm.addEventListener("submit", async (event) => {
  event.preventDefault();
  authStatus.textContent = "Signing in…";
  try {
    await signInWithEmailAndPassword(auth, document.querySelector("#email").value.trim(), document.querySelector("#password").value);
  } catch (error) {
    console.error("Sign-in failed.", error);
    showAuthError(error);
  }
});

registerButton.addEventListener("click", async () => {
  authStatus.textContent = "Creating account…";
  try {
    await createUserWithEmailAndPassword(auth, document.querySelector("#email").value.trim(), document.querySelector("#password").value);
  } catch (error) {
    console.error("Account creation failed.", error);
    showAuthError(error);
  }
});

document.querySelector("#sign-out").addEventListener("click", async () => {
  try {
    await signOut(auth);
  } catch (error) {
    console.error("Sign-out failed.", error);
    questStatus.textContent = "Sign-out failed. Try again.";
  }
});

onAuthStateChanged(auth, (user) => {
  const signedIn = Boolean(user);
  authPanel.classList.toggle("hidden", signedIn);
  questPanel.classList.toggle("hidden", !signedIn);
  if (user) {
    loadQuest(user);
  }
});
