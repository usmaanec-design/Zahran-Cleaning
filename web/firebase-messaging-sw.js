/* Firebase Messaging Service Worker */
/* eslint-disable no-undef */
importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-messaging-compat.js');

// Your web app's Firebase configuration (public)
const firebaseConfig = {
  apiKey: 'AIzaSyA8vZb4jn9vO9kmZlzJhIl5yITY8Grfhuw',
  appId: '1:296313195534:web:ef939f5b7cbb5bb4e3405f',
  messagingSenderId: '296313195534',
  projectId: 'zahran-cleaning-6cfb5',
  authDomain: 'zahran-cleaning-6cfb5.firebaseapp.com',
  storageBucket: 'zahran-cleaning-6cfb5.firebasestorage.app',
  measurementId: 'G-XSTTJ9320H',
};

firebase.initializeApp(firebaseConfig);
const messaging = firebase.messaging();

// Handle background messages
messaging.onBackgroundMessage((payload) => {
  const notificationTitle = payload.notification?.title || 'Notification';
  const notificationOptions = {
    body: payload.notification?.body || '',
    icon: '/icons/favicon-192.png',
    data: payload.data || {},
  };
  self.registration.showNotification(notificationTitle, notificationOptions);
});
