/*eslint-disable*/
const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendJobNotification = functions.firestore
    .document("jobs/{jobId}")
    .onCreate(async (snap, context) => {
      const job = snap.data();
      const jobId = context.params.jobId;

      const topic = job.category || "jobs";

      const payload = {
        notification: {
          title: "New Job Available 🚀",
          body: `${job.title} at ${job.company}`,
        },
        data: {
        jobId: jobId,
        },
        topic: "jobs",
      };

      await admin.messaging().send(payload);

      console.log("Notification sent");
    });
