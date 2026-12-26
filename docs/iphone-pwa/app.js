const status = document.querySelector("#status");

function setStatus(message) {
  status.textContent = message;
}

document.querySelector("#copyButton").addEventListener("click", async () => {
  const text = document.querySelector("#copyText").value;
  await navigator.clipboard.writeText(text);
  setStatus("تم النسخ إلى الحافظة.");
});

document.querySelector("#openButton").addEventListener("click", () => {
  const value = document.querySelector("#urlText").value.trim();
  let url;
  try {
    url = new URL(value);
  } catch {
    setStatus("أدخل رابطاً صالحاً.");
    return;
  }

  const allowed = ["http:", "https:", "tel:", "sms:", "mailto:", "maps:", "shortcuts:"];
  if (!allowed.includes(url.protocol)) {
    setStatus("نوع الرابط غير مدعوم.");
    return;
  }
  window.location.href = url.href;
});

document.querySelector("#notificationButton").addEventListener("click", async () => {
  if (!("Notification" in window)) {
    setStatus("الإشعارات غير مدعومة في هذا المتصفح.");
    return;
  }
  const permission = await Notification.requestPermission();
  if (permission !== "granted") {
    setStatus("لم يتم منح إذن الإشعارات.");
    return;
  }
  const text = document.querySelector("#notificationText").value || "Phone Harness";
  new Notification("Phone Harness", { body: text });
  setStatus("تمت جدولة الإشعار.");
});

const taskKey = "phone-harness-ios-tasks";
const tasksElement = document.querySelector("#tasks");

function readTasks() {
  return JSON.parse(localStorage.getItem(taskKey) || "[]");
}

function renderTasks() {
  tasksElement.replaceChildren();
  for (const task of readTasks()) {
    const item = document.createElement("li");
    item.textContent = task;
    tasksElement.appendChild(item);
  }
}

document.querySelector("#taskButton").addEventListener("click", () => {
  const text = document.querySelector("#taskText").value.trim();
  if (!text) return;
  const tasks = readTasks();
  tasks.push(text);
  localStorage.setItem(taskKey, JSON.stringify(tasks));
  document.querySelector("#taskText").value = "";
  renderTasks();
  setStatus("تم حفظ المهمة.");
});

renderTasks();

if ("serviceWorker" in navigator) {
  navigator.serviceWorker.register("./sw.js").catch(() => {});
}
