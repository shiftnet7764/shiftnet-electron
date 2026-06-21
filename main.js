const { app, BrowserWindow, session } = require('electron');
const path = require('path');

const URL = 'https://www.shiftnet.ca';

function createWindow() {
  const win = new BrowserWindow({
    width: 1280,
    height: 800,
    minWidth: 800,
    minHeight: 600,
    title: 'ShiftNet',
    icon: path.join(__dirname, 'build', 'icon.ico'),
    webPreferences: {
      nodeIntegration: false,
      contextIsolation: true,
      partition: 'persist:shiftnet',
    },
  });

  win.setMenuBarVisibility(false);
  win.loadURL(URL);

  win.webContents.on('did-fail-load', (_e, code, desc) => {
    win.loadFile(path.join(__dirname, 'offline.html'));
    console.error('Chargement échoué:', code, desc);
  });

  win.webContents.setWindowOpenHandler(({ url }) => {
    if (url.startsWith('https://www.shiftnet.ca') || url.startsWith('https://shiftnet.ca')) {
      return { action: 'allow' };
    }
    require('electron').shell.openExternal(url);
    return { action: 'deny' };
  });
}

app.whenReady().then(createWindow);

app.on('window-all-closed', () => {
  app.quit();
});

app.on('activate', () => {
  if (BrowserWindow.getAllWindows().length === 0) createWindow();
});
