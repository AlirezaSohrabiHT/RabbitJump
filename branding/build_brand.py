"""Original pixel rabbit mark; regenerate PNG/SVG and portable Persian brand guide."""
from pathlib import Path
import base64
from PIL import Image, ImageDraw

ROOT = Path(__file__).parent
palette = {'o':'#234537','w':'#fff7e5','s':'#d7c6a1','p':'#df9290','e':'#182f2a'}
rows = [
'................................',
'.......ooo..........ooo.........',
'......owwwo........owwwo........',
'......owpwo........owpwo........',
'......owpwo........owpwo........',
'......owpwo........owpwo........',
'......owpwo........owpwo........',
'......owpwo........owpwo........',
'......owwwo........owwwo........',
'.......owwo........owwo.........',
'.......owwwoooooooowwwo.........',
'......owwwwwwwwwwwwwwwo........',
'.....owwwwwwwwwwwwwwwwwo.......',
'....owwwwwwwwwwwwwwwwwwwo......',
'....owwwwwwwwwwwwwwwwwwwo......',
'...owwwwwwwwwwwwwwwwwwwwwo.....',
'...owwwweewwwwwwweewwwwwwo.....',
'...owwwweewwwwwwweewwwwwwo.....',
'...owwwwwwwwwwwwwwwwwwwwwo.....',
'...owwppwwwwppwwwwppwwwwwo.....',
'....owppwwwwppwwwwppwwwwo......',
'....owwwwwwwwwwwwwwwwwwo.......',
'.....oswwwwwwwwwwwwwwso........',
'......osswwwwwwwwwwsso.........',
'.......oossssssssssoo..........',
'.........oooooooooo............',
]
img=Image.new('RGB',(48,48),'#24563f'); d=ImageDraw.Draw(img)
# Quiet pixel corners; orange ground stripe, no text inside icon.
d.rectangle((5,40,42,42),fill='#ae481c')
rects=[]
for y,row in enumerate(rows):
 for x,c in enumerate(row):
  if c in palette:
   xx,yy=x+9,y+7
   d.point((xx,yy),fill=palette[c])
   rects.append(f'<rect x="{xx}" y="{yy}" width="1" height="1" fill="{palette[c]}"/>')
for size in (48,192,512,1024):
 img.resize((size,size),Image.Resampling.NEAREST).save(ROOT/f'icon-{size}.png')
svg='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" shape-rendering="crispEdges"><rect width="48" height="48" fill="#24563f"/><rect x="5" y="40" width="38" height="3" fill="#ae481c"/>'+''.join(rects)+'</svg>'
(ROOT/'icon.svg').write_text(svg,encoding='utf-8')
icon='data:image/png;base64,'+base64.b64encode((ROOT/'icon-512.png').read_bytes()).decode()
html='''<!doctype html><html lang="fa" dir="rtl"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>راهنمای هویت گوش‌دراز — بازیجو</title><style>
:root{--ink:#234537;--cream:#fff7e5;--green:#24563f;--orange:#ae481c}*{box-sizing:border-box}body{margin:0;background:var(--cream);color:var(--ink);font:18px/1.95 Tahoma,Arial,sans-serif}main{max-width:1100px;margin:auto;padding:48px 6vw}header{border-bottom:5px solid var(--ink);padding-bottom:36px;display:flex;gap:40px;align-items:center}header img{width:192px;image-rendering:pixelated}h1{font-size:clamp(34px,6vw,68px);line-height:1.6;margin:0}h2{font-size:28px;margin:0 0 20px}p{margin:12px 0}section{padding:36px 0;border-bottom:1px solid #b9bca1}.eyebrow{color:var(--orange);font-size:16px}code{direction:ltr;unicode-bidi:isolate;display:inline-block}small{font-size:15px}.swatches{display:flex;flex-wrap:wrap;gap:18px}.swatch{flex:1;min-width:130px}.chip{height:80px;border:2px solid var(--ink)}.marks{display:flex;gap:30px;align-items:center;flex-wrap:wrap}.marks img{image-rendering:pixelated}.wordmark{font-size:42px;font-weight:bold}.wordmark span{display:block;font-size:19px;font-weight:normal}.rule{background:#e8e4ce;padding:16px 24px}table{width:100%;border-collapse:collapse}td,th{text-align:right;border-bottom:1px solid #ccc9b2;padding:12px}button{background:var(--orange);color:var(--cream);font:inherit;border:3px solid var(--ink);padding:10px 24px}footer{padding-top:30px;font-size:15px}@media(max-width:600px){header{flex-direction:column;align-items:flex-start}header img{width:144px}}@media print{main{padding:0}section{break-inside:avoid}button{display:none}}
</style><main><header><img src="ICON" alt="نشان پیکسلی سر خرگوش"><div><div class="eyebrow">بازیجو / BAZIJO — راهنمای هویت، ویرایش ۱</div><h1>گوش‌دراز</h1><p>پرش جنگلی</p><p>یک پرش کوچک، یک ماجراجویی بزرگ</p></div></header>
<section><h2>۰۱ / شخصیت و نام</h2><p>دوستانه، بازیگوش، آرام. جهان کوچک پیکسلی با یک قهرمان واضح و یک حرکت ساده: پرش.</p><table><tr><th>نام فروشگاهی</th><td>گوش‌دراز: پرش جنگلی</td></tr><tr><th>English</th><td>Gooshderaz: Forest Hop</td></tr><tr><th>ناشر</th><td>بازیجو / Bazijo — نام نوشتاری، بدون لوگوی مستقل</td></tr><tr><th>شناسه بسته</th><td><code>com.bazijo.gooshderaz</code></td></tr><tr><th>نسخه آغازین</th><td><code>1.0.0 / code 1</code></td></tr></table><p class="rule">نام پیشنهادی تأیید شده است؛ بررسی تداخل نام و علامت تجاری هنوز انجام نشده است. این راهنما تأیید حقوقی نیست.</p></section>
<section><h2>۰۲ / نشان و نوشتار</h2><div class="marks"><img src="ICON" width="144" alt="آیکون اصلی"><div class="wordmark">گوش‌دراز<span>پرش جنگلی · ساختهٔ بازیجو</span></div><img src="ICON" width="48" alt="آزمون خوانایی آیکون کوچک"></div><p>گوش‌های بلند، صورت کرم، زمینه سبز. آیکون بدون نوشته؛ نام کامل در صفحه فروشگاه و بنرها. نشان اصلی PNG/SVG است؛ نوشتار فارسی در این صفحه متن زنده است، نه فایل لوگوی منحنی‌شده.</p><p>فضای خالی پیرامون نشان: دست‌کم یک‌هشتم عرض آن. حداقل نمایش پیشنهادی: ۴۸ پیکسل. تصویر مربعی را نکشید؛ گوش‌ها را نبرید؛ سایه، درخشش یا رنگ جدید اضافه نکنید. پیش‌نمایش ماسک‌های آیکون اندروید پیش از انتشار لازم است.</p></section>
<section><h2>۰۳ / رنگ‌ها</h2><div class="swatches">SWATCHES</div><p>کرم روی سبز برای کنترل‌های ثانویه؛ کرم روی نارنجی برای عمل اصلی؛ سبز تیره روی کرم برای متن. صورتی فقط جزئیات گوش و صورت. رنگ به‌تنهایی حامل پیام نباشد.</p></section>
<section><h2>۰۴ / تایپوگرافی و پیکسل</h2><p>متن فارسی راست‌به‌چپ، اعداد فارسی، جمله کوتاه. تصویر بازی روی شبکه ۱۸۰ × ۳۲۰، با بزرگ‌نمایی صحیح و فیلتر نزدیک‌ترین همسایه. متن رابط عمداً نرم و خوانا بماند.</p><p>پیشنهاد قلم قابل‌بسته‌بندی: Vazirmatn با مجوز SIL OFL؛ هنوز در پروژه نصب نشده است. نسخه فعلی از قلم سیستم استفاده می‌کند. Tahoma را بدون مجوز بازتوزیع نکنید. قبل از انتشار، قلم و مجوز آن را در همه دستگاه‌ها بررسی کنید.</p></section>
<section><h2>۰۵ / لحن و رابط</h2><p>«شروع بازی»، «دوباره بازی کن»، «عالی! دو امتیاز». راهنمایی روشن، بدون سرزنش بازیکن. دکمه اصلی نارنجی؛ بازگشت سبز. مرز چهارگوش؛ هدف لمس بزرگ؛ کنتراست و خوانایی بر تزئین مقدم.</p><button>شروع بازی</button><p>اعتبار ناشر: «ساختهٔ بازیجو». تبلیغ، خرید، حساب کاربری یا جدول آنلاین در نسخه فعلی وجود ندارد.</p></section>
<section><h2>۰۶ / بسته انتشار</h2><p>آیکون‌های PNG در اندازه‌های ۴۸، ۱۹۲، ۵۱۲ و ۱۰۲۴ و SVG اصلی. این اندازه‌ها دارایی برند هستند، نه ادعای الزام فعلی بازار.</p><ul><li>اسکرین‌شات فقط از بازی واقعی؛ بدون ادعای گمراه‌کننده.</li><li>کلید امضای انتشار بیرون از Git، با پشتیبان امن.</li><li>نسخه آزمایشی قبلی شناسه متفاوت دارد؛ امتیاز آن خودکار منتقل نمی‌شود.</li><li>بررسی نهایی روی تلفن: لمس، صدا، ذخیره، توقف، صفحه بلند، اجرای آفلاین.</li><li>نیازمندی‌های فعلی بازار، سیاست حریم خصوصی و امضای انتشار پیش از بارگذاری بررسی شوند.</li></ul></section><footer>نشان پیکسلی اختصاصی این پروژه. دارایی بدون موسیقی یا تصویر شخص ثالث. این سند خودبسنده است و از بخش چاپ مرورگر می‌توان آن را PDF کرد.</footer></main></html>'''
swatches=''.join(f'<div class="swatch"><div class="chip" style="background:{c}"></div><strong>{name}</strong><br><code>{c}</code></div>' for name,c in [('جنگل','#24563f'),('جوهر','#234537'),('کرم','#fff7e5'),('هویج','#ae481c'),('گوش','#df9290')])
(ROOT/'brand-book.html').write_text(html.replace('ICON',icon).replace('SWATCHES',swatches),encoding='utf-8')
assert all((ROOT/f'icon-{n}.png').is_file() for n in (48,192,512,1024))
print('Created original icons, SVG, Persian brand-book.html')
