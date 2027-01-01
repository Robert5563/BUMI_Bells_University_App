const express = require('express');
const admin = require('firebase-admin');

// Service account is stored as a JSON string in the environment variable
const serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT);

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();
const messaging = admin.messaging();
const app = express();
const PORT = process.env.PORT || 3000;

// Health check — also used by UptimeRobot to keep Render alive
app.get('/', (_, res) => res.send('BUMI notification server is running'));

// ─── Helper: send to a topic ──────────────────────────────────────────────────

async function sendToTopic(topic, title, body, data) {
  try {
    await messaging.send({
      topic,
      notification: { title, body },
      data,
      android: {
        notification: { channelId: 'bumi_channel', priority: 'high' },
      },
      apns: {
        payload: { aps: { sound: 'default' } },
      },
    });
    console.log(`Sent to topic "${topic}": ${title}`);
  } catch (e) {
    console.error(`FCM error for topic "${topic}":`, e.message);
  }
}

// ─── Listen for new chat messages ─────────────────────────────────────────────

let messagesReady = false;

db.collectionGroup('messages').onSnapshot((snapshot) => {
  // Skip the initial backfill of existing documents
  if (!messagesReady) {
    messagesReady = true;
    console.log(`Chat listener ready (${snapshot.size} existing messages ignored)`);
    return;
  }

  snapshot.docChanges().forEach((change) => {
    if (change.type !== 'added') return;
    const msg = change.doc.data();
    if (msg.deleted) return;

    // Path is: chat/{groupId}/messages/{msgId}
    const groupId = change.doc.ref.parent.parent?.id;
    if (!groupId) return;

    const body =
      msg.messageType === 'text'
        ? (msg.message || '').substring(0, 100)
        : msg.attachmentName
        ? `📎 ${msg.attachmentName}`
        : '📎 Attachment';

    sendToTopic(
      `group_${groupId}`,
      msg.senderName || 'New message',
      body,
      { type: 'chat', groupId },
    );
  });
});

// ─── Listen for new announcements ─────────────────────────────────────────────

let announcementsReady = false;

db.collection('announcements').onSnapshot((snapshot) => {
  if (!announcementsReady) {
    announcementsReady = true;
    console.log(`Announcements listener ready (${snapshot.size} existing ignored)`);
    return;
  }

  snapshot.docChanges().forEach((change) => {
    if (change.type !== 'added') return;
    const ann = change.doc.data();

    const dept = ann.department || 'all';
    const topic =
      dept === 'all'
        ? 'all_announcements'
        : `dept_${dept.replace(/ /g, '_').replace(/[^a-zA-Z0-9_-]/g, '')}`;

    const body = (ann.content || '').substring(0, 100);

    sendToTopic(
      topic,
      ann.title || 'New Announcement',
      body,
      { type: 'announcement' },
    );
  });
});

// ─── Start server ─────────────────────────────────────────────────────────────

app.listen(PORT, () => {
  console.log(`BUMI notification server listening on port ${PORT}`);
});
