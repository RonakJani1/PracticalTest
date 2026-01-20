// Firebase Cloud Function: send push when a new batch is ingested.
// Setup:
// 1) firebase init functions
// 2) npm install firebase-admin firebase-functions
// 3) Deploy: firebase deploy --only functions

const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.notifyOnBatchIngest = functions.firestore
  .document("users/{userId}/batches/{batchId}")
  .onCreate(async (snap, context) => {
    const { userId, batchId } = context.params;
    const batchData = snap.data() || {};
    const count = (batchData.count || 0).toString();

    // Collect device tokens
    const tokensSnap = await admin
      .firestore()
      .collection("users")
      .doc(userId)
      .collection("deviceTokens")
      .get();

    const tokens = tokensSnap.docs.map(d => d.id);
    if (tokens.length === 0) return null;

    const message = {
      notification: {
        title: "Batch ingested",
        body: `Uploaded ${count} events`,
      },
      data: {
        batchId: batchId,
        userId: userId,
      },
      tokens,
    };

    return admin.messaging().sendEachForMulticast(message);
  });
