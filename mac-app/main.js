// The Mac shell around index.html: one window, a Dock icon with the date, and a badge for pages waiting.
const {app,BrowserWindow,Menu,ipcMain,nativeImage}=require('electron'),path=require('path');
let win,quitting=false;
if(!app.requestSingleInstanceLock())app.quit();
function open(){
  if(win&&!win.isDestroyed()){win.show();win.focus();return}
  win=new BrowserWindow({width:420,height:740,minWidth:320,minHeight:540,show:false,titleBarStyle:'hiddenInset',backgroundColor:'#dccfbb',
    webPreferences:{preload:path.join(__dirname,'preload.js'),backgroundThrottling:false,devTools:false}});
  win.webContents.setWindowOpenHandler(()=>({action:'deny'}));
  win.webContents.on('will-navigate',e=>e.preventDefault());
  win.once('ready-to-show',()=>win.show());
  win.on('close',e=>{if(process.platform==='darwin'&&!quitting){e.preventDefault();win.hide()}});   // the red button hides it; Cmd+Q quits
  win.loadFile('index.html');
}
ipcMain.handle('badge',(_,t)=>{app.dock?.setBadge(String(t).slice(0,6))});
ipcMain.handle('icon',(_,u)=>{if(typeof u!=='string'||!u.startsWith('data:image/png;base64,'))return;const i=nativeImage.createFromDataURL(u);if(!i.isEmpty())app.dock?.setIcon(i)});
app.on('before-quit',()=>{quitting=true});
app.on('second-instance',open);app.on('activate',open);
app.on('window-all-closed',()=>{if(process.platform!=='darwin')app.quit()});
app.whenReady().then(()=>{Menu.setApplicationMenu(Menu.buildFromTemplate([{role:'appMenu'},{role:'editMenu'},{role:'windowMenu'}]));open()});
