/* Cloud Functions to send FCM on new pending tasks */
const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

// Helper to build notification payload
function buildNotification(task) {
  const title = 'New Complaint';
  const body = task.reason ? String(task.reason) : 'You have a new pending task.';
  return {
    notification: { title, body },
    data: {
      taskId: task.id || '',
      status: task.status || '',
      supervisorId: task.supervisorId || '',
    },
  };
}

// Trigger on task creation (only send if status is pending)
exports.onTaskCreateSendToSupervisor = functions.firestore
  .document('tasks/{taskId}')
  .onCreate(async (snap, context) => {
    const task = { id: context.params.taskId, ...snap.data() };
    const status = (task.status || '').toString().toLowerCase();
    const supervisorId = task.supervisorId;

    if (!supervisorId) {
      console.log('No supervisorId on task; skipping FCM. taskId=', task.id);
      return null;
    }
    if (status !== 'pending') {
      console.log('Task not pending; skipping FCM. status=', status);
      return null;
    }

    const message = buildNotification(task);

    const topic = `supervisor_${supervisorId}`;
    try {
      await admin.messaging().send({ ...message, topic });
      console.log('Sent FCM to topic:', topic);
    } catch (e) {
      console.error('Error sending to topic', topic, e);
    }

    return null;
  });
