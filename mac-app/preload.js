// Gives the page the same small "desktop" interface it uses inside Claude. Saving stays on this Mac.
const {contextBridge,ipcRenderer}=require('electron');
const desktop={window:{setOptions:async()=>{}},app:{dock:{setBadge:t=>ipcRenderer.invoke('badge',t),setIcon:u=>ipcRenderer.invoke('icon',u)}}};
contextBridge.exposeInMainWorld('claude',{use:async n=>n==='desktop'?desktop:null});
