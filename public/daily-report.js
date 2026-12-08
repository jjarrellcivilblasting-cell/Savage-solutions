const $ = id => document.getElementById(id);
const form = $('dailyReportForm');
const fields = [['reportProject','Project'],['reportTrade','Trade / division'],['reportDate','Date'],['reportWork','Work performed'],['reportEquipment','Equipment'],['reportSafety','Safety observations'],['reportDelays','Delays'],['reportNext','Next shift']];
let photoURLs = [];
let photoGeneration = 0;
let loading = false;
let photoFailed = false;
function revokePhotos() {
  photoURLs.forEach(url => URL.revokeObjectURL(url));
  photoURLs = [];
  $('reportPhotosPreview').replaceChildren();
}
function invalidate() {
  $('reportApprove').checked = false;
  $('reportPrint').disabled = true;
  $('reportPreview').textContent = fields.map(([id,label]) => label + ':\n' + ($(id).value.trim() || 'Not recorded')).join('\n\n') + '\n\nPhotos: ' + photoURLs.length;
}
form.addEventListener('input', event => { if(event.target.id !== 'reportApprove') invalidate(); });
$('reportDate').value = new Date().toLocaleDateString('en-CA');
$('reportPhotos').addEventListener('change', async () => {
  const generation = ++photoGeneration;
  loading = true; photoFailed = false;
  revokePhotos(); invalidate();
  const files = [...$('reportPhotos').files];
  if(files.length > 25 || files.some(f => !['image/jpeg','image/png','image/webp'].includes(f.type) || f.size > 8_000_000)) {
    $('reportStatus').textContent = 'Choose at most 25 JPEG, PNG or WebP images, up to 8 MB each.';
    $('reportPhotos').value = ''; photoFailed = true; loading = false; return;
  }
  $('reportStatus').textContent = 'Checking images…';
  for(const file of files) {
    const url = URL.createObjectURL(file);
    const img = new Image();
    img.src = url;
    try {
      await img.decode();
      if(generation !== photoGeneration) { URL.revokeObjectURL(url); return; }
      if(img.naturalWidth * img.naturalHeight > 30_000_000) throw new Error('Image too large');
      img.alt = 'Report photo ' + (photoURLs.length + 1);
      photoURLs.push(url);
      $('reportPhotosPreview').append(img);
    } catch {
      URL.revokeObjectURL(url);
      if(generation !== photoGeneration) return;
      photoFailed = true;
    }
  }
  if(generation !== photoGeneration) return;
  loading = false;
  $('reportStatus').textContent = photoFailed ? 'Some photos failed to load. Reselect images before printing.' : photoURLs.length + ' photos ready. Kept in this browser only.';
  invalidate();
});
$('reportApprove').addEventListener('change', () => {
  $('reportPrint').disabled = !$('reportApprove').checked || !form.checkValidity() || loading || photoFailed;
});
form.addEventListener('submit', event => {
  event.preventDefault();
  if(!$('reportApprove').checked || !form.reportValidity() || loading || photoFailed) return;
  document.body.classList.add('printing-report');
  try { window.print(); } finally { document.body.classList.remove('printing-report'); }
});
$('reportClear').addEventListener('click', () => {
  ++photoGeneration; loading = false; photoFailed = false;
  revokePhotos(); form.reset(); $('reportStatus').textContent = ''; invalidate();
});
window.addEventListener('pagehide', () => { ++photoGeneration; revokePhotos(); });
invalidate();
