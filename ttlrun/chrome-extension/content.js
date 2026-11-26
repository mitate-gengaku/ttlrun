(() => {
  const targetButton = document.querySelector("button");
  
  targetButton.onclick = (e) => {
    const host = e.target.value

    // 最終的な検証は PC 側 (run-ttl.ps1) で行う。ここは入力ミス防止用
    if (!/^[A-Za-z0-9.-]{1,253}$/.test(host)) { alert('ホスト名が不正です'); return; }
    location.href = 'ttlrun://' + host;
  }
})()