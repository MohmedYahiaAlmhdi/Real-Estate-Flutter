importScripts("https://www.gstatic.com/firebasejs/9.22.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/9.22.0/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyC6V64BPOxlSuWXE5sqtDbT9s8ua1TR4XY",
  authDomain: "elite-estate-9ceac.firebaseapp.com",
  projectId: "elite-estate-9ceac",
  storageBucket: "elite-estate-9ceac.firebasestorage.app",
  messagingSenderId: "608949531314",
  appId: "1:608949531314:web:6ff54434ca3f3f68618fab",
  measurementId: "G-Y41F805EMN"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);
  
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: 'assets/icons/app_icon.jpg'
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});