(function(){
  'use strict';
  var WA='https://wa.me/966594243649?text=';
  function $(id){return document.getElementById(id);}
  function all(sel,root){return Array.prototype.slice.call((root||document).querySelectorAll(sel));}
  function clean(v,max){return String(v||'').replace(/\s+/g,' ').trim().slice(0,max||500);}
  function clampNumber(input){
    if(!input || input.value==='') return 0;
    var v=parseFloat(input.value);
    if(!isFinite(v) || v<0){input.value='';return 0;}
    var max=parseFloat(input.getAttribute('max'));
    if(isFinite(max) && v>max){v=max;input.value=String(max);}
    return v;
  }
  function fmt(v){return (Math.round(v*10)/10).toString().replace(/\.0$/,'');}
  function norm(s){
    return String(s||'').toLowerCase()
      .replace(/[أإآ]/g,'ا').replace(/ة/g,'ه').replace(/ى/g,'ي').replace(/ؤ/g,'و').replace(/ئ/g,'ي')
      .replace(/[\u064B-\u0652]/g,'').replace(/[-_/]+/g,' ').replace(/\s+/g,' ').trim();
  }
  function tokens(v){return String(v||'').split(/\s+/).filter(Boolean);}
  function hasToken(v,token){return token==='all' || tokens(v).indexOf(token)!==-1;}

  /* ===== الكتالوج والفلاتر ===== */
  var cards=all('#productGrid .card');
  var activeCat='all';
  var headerSearch=$('searchInput'), catalogSearch=$('catalogSearch');
  var brandFilter=$('brandFilter'), diameterFilter=$('diameterFilter'), powerFilter=$('powerFilter'), voltageFilter=$('voltageFilter');
  function applyFilter(){
    var q=norm(catalogSearch.value.slice(0,80));
    var qTokens=q?q.split(' '):[];
    var visible=0;
    cards.forEach(function(card){
      var hay=norm(card.getAttribute('data-search')+' '+card.textContent);
      var qOk=qTokens.every(function(t){return hay.indexOf(t)!==-1;});
      var show=hasToken(card.getAttribute('data-cat'),activeCat) && qOk &&
        hasToken(card.getAttribute('data-brand'),brandFilter.value) &&
        hasToken(card.getAttribute('data-diameter'),diameterFilter.value) &&
        hasToken(card.getAttribute('data-power'),powerFilter.value) &&
        hasToken(card.getAttribute('data-voltage'),voltageFilter.value);
      card.hidden=!show;
      if(show) visible++;
    });
    $('resultCount').textContent=visible+' من '+cards.length+' منتج';
    $('noResults').classList.toggle('show',visible===0);
  }
  function setCategory(cat,scroll){
    activeCat=cat;
    all('.filter-tabs button[data-filter]').forEach(function(b){b.classList.toggle('active',b.getAttribute('data-filter')===cat);});
    applyFilter();
    if(scroll) $('products').scrollIntoView({behavior:'smooth'});
  }
  function clearFilters(scroll){
    activeCat='all'; headerSearch.value=''; catalogSearch.value='';
    brandFilter.value='all'; diameterFilter.value='all'; powerFilter.value='all'; voltageFilter.value='all';
    all('.filter-tabs button[data-filter]').forEach(function(b){b.classList.toggle('active',b.getAttribute('data-filter')==='all');});
    applyFilter();
    if(scroll) $('products').scrollIntoView({behavior:'smooth'});
  }
  all('[data-filter]').forEach(function(el){el.addEventListener('click',function(){setCategory(el.getAttribute('data-filter'),true);});});
  all('[data-use-cat]').forEach(function(el){el.addEventListener('click',function(){setCategory(el.getAttribute('data-use-cat'),true);});});
  [brandFilter,diameterFilter,powerFilter,voltageFilter].forEach(function(el){el.addEventListener('change',applyFilter);});
  function syncSearch(source,target){
    target.value=source.value.slice(0,80);
    applyFilter();
  }
  headerSearch.addEventListener('input',function(){syncSearch(headerSearch,catalogSearch);});
  catalogSearch.addEventListener('input',function(){syncSearch(catalogSearch,headerSearch);});
  $('searchForm').addEventListener('submit',function(e){e.preventDefault();applyFilter();$('products').scrollIntoView({behavior:'smooth'});});
  $('clearFilters').addEventListener('click',function(){clearFilters(false);});
  all('[data-clear-filters]').forEach(function(b){b.addEventListener('click',function(){clearFilters(true);});});
  all('[data-count-for]').forEach(function(el){
    var cat=el.getAttribute('data-count-for'),n=0;
    cards.forEach(function(c){if(hasToken(c.getAttribute('data-cat'),cat))n++;});
    el.textContent=n;
  });
  applyFilter();

  /* ===== النوافذ ===== */
  var lastFocus=null,lastScroll=0;
  function openModal(m){
    lastFocus=document.activeElement;lastScroll=window.scrollY;
    m.hidden=false;m.classList.add('open');document.body.classList.add('modal-open');
    var box=m.querySelector('.modal-box'); if(box) box.scrollTop=0;
    var c=m.querySelector('.modal-close'); if(c) c.focus();
  }
  function closeModal(m){
    m.classList.remove('open');m.hidden=true;document.body.classList.remove('modal-open');
    window.scrollTo(0,lastScroll);
    if(lastFocus&&lastFocus.focus) lastFocus.focus();
  }
  var contactModal=$('contactModal'),brandModal=$('brandModal'),productModal=$('productModal'),cartModal=$('cartModal');
  all('[data-open-contact]').forEach(function(b){b.addEventListener('click',function(){openModal(contactModal);});});
  all('[data-close-contact]').forEach(function(b){b.addEventListener('click',function(){closeModal(contactModal);});});
  all('[data-close-brand]').forEach(function(b){b.addEventListener('click',function(){closeModal(brandModal);});});
  all('[data-close-product]').forEach(function(b){b.addEventListener('click',function(){closeModal(productModal);});});
  all('[data-close-cart]').forEach(function(b){b.addEventListener('click',function(){closeModal(cartModal);});});
  document.addEventListener('keydown',function(e){
    if(e.key!=='Escape')return;
    if(cartModal.classList.contains('open'))closeModal(cartModal);
    else if(productModal.classList.contains('open'))closeModal(productModal);
    else if(brandModal.classList.contains('open'))closeModal(brandModal);
    else if(contactModal.classList.contains('open'))closeModal(contactModal);
  });

  /* ===== سلة طلب التسعيرة: بنود منتجات فقط في ذاكرة الصفحة ===== */
  var cart=new Map();
  var toastTimer=null;
  function showToast(text){
    $('toastText').textContent=text;
    $('toast').classList.add('show');
    window.clearTimeout(toastTimer);
    toastTimer=window.setTimeout(function(){$('toast').classList.remove('show');},2600);
  }
  function cartTotalQty(){var n=0;cart.forEach(function(item){n+=item.qty;});return n;}
  function renderCart(){
    var box=$('cartItems');box.replaceChildren();
    cart.forEach(function(item,key){
      var row=document.createElement('div');row.className='cart-item';
      var info=document.createElement('div');
      var title=document.createElement('b');title.textContent=item.title;info.appendChild(title);
      if(item.detail){var detail=document.createElement('small');detail.textContent=item.detail;info.appendChild(detail);}
      row.appendChild(info);
      var qty=document.createElement('div');qty.className='qty-control';
      var minus=document.createElement('button');minus.type='button';minus.textContent='−';minus.setAttribute('aria-label','إنقاص كمية '+item.title);
      var out=document.createElement('output');out.textContent=String(item.qty);out.setAttribute('aria-live','polite');
      var plus=document.createElement('button');plus.type='button';plus.textContent='+';plus.setAttribute('aria-label','زيادة كمية '+item.title);
      minus.addEventListener('click',function(){item.qty=Math.max(1,item.qty-1);renderCart();});
      plus.addEventListener('click',function(){item.qty=Math.min(99,item.qty+1);renderCart();});
      qty.appendChild(minus);qty.appendChild(out);qty.appendChild(plus);row.appendChild(qty);
      var remove=document.createElement('button');remove.type='button';remove.className='remove-item';remove.textContent='حذف البند';
      remove.addEventListener('click',function(){cart.delete(key);renderCart();showToast('حُذف البند من طلب التسعيرة');});
      row.appendChild(remove);box.appendChild(row);
    });
    var total=cartTotalQty();
    all('[data-cart-count]').forEach(function(el){el.textContent=String(total);});
    $('cartEmpty').hidden=cart.size!==0;
    $('cartBar').classList.toggle('show',cart.size>0);
    document.body.classList.toggle('has-cart',cart.size>0);
    $('cartBarTitle').textContent='طلب التسعيرة · '+total+' بند';
    $('cartBarSub').textContent=cart.size+' صنف — راجع الكميات وأرسلها واتساب';
    syncCartMessage();
  }
  function addToCart(title,detail,button){
    title=clean(title,220);detail=clean(detail,500);
    if(!title)return;
    var key=title+'||'+detail;
    if(cart.has(key)){var item=cart.get(key);item.qty=Math.min(99,item.qty+1);}
    else cart.set(key,{title:title,detail:detail,qty:1});
    renderCart();showToast('أُضيف إلى طلب التسعيرة: '+title);
    if(button){
      var old=button.textContent;button.textContent='أُضيف ✓';button.classList.add('added');
      window.setTimeout(function(){button.textContent=old;button.classList.remove('added');},1600);
    }
  }
  all('[data-add-title]').forEach(function(btn){
    btn.addEventListener('click',function(){addToCart(btn.getAttribute('data-add-title'),'',btn);});
  });
  all('[data-open-cart]').forEach(function(btn){btn.addEventListener('click',function(){renderCart();openModal(cartModal);});});
  $('clearCart').addEventListener('click',function(){cart.clear();renderCart();showToast('أُفرغت سلة طلب التسعيرة');});
  function syncCartMessage(){
    var lines=['السلام عليكم الاختيار التقني، أرغب في طلب تسعيرة للبنود التالية:'];
    var i=1;
    cart.forEach(function(item){
      lines.push(i+'. '+item.title+' — الكمية: '+item.qty);
      if(item.detail)lines.push('   '+item.detail);
      i++;
    });
    var name=clean($('cartName').value,80),city=clean($('cartCity').value,60),type=clean($('cartType').value,80),note=clean($('cartNote').value,160),notes=clean($('cartNotes').value,500);
    if(name)lines.push('الاسم / الشركة: '+name);
    if(city)lines.push('المدينة: '+city);
    lines.push('نوع الطلب: '+type);
    if(note)lines.push('ملاحظة: '+note);
    if(notes)lines.push('بيانات فنية إضافية: '+notes);
    var send=$('cartSend');
    send.href=WA+encodeURIComponent(lines.join('\n'));
    if(cart.size===0)send.setAttribute('disabled','disabled');else send.removeAttribute('disabled');
  }
  ['cartName','cartCity','cartType','cartNote','cartNotes'].forEach(function(id){
    $(id).addEventListener('input',syncCartMessage);$(id).addEventListener('change',syncCartMessage);
  });
  renderCart();

  /* ===== صفحة الماركة من شعارها ===== */
  var currentBrandKey='';
  all('[data-open-brand]').forEach(function(btn){
    btn.addEventListener('click',function(){
      var key=btn.getAttribute('data-open-brand'),name=btn.getAttribute('data-brand-name'),logo=btn.getAttribute('data-brand-logo');
      currentBrandKey=key;
      var src=document.querySelector('[data-brand-detail="'+key+'"]');
      $('brandModalTitle').textContent='كل ما يخص ماركة '+name;
      $('brandModalSub').textContent='منتجاتها وموديلاتها وصورها وشرحها من الداتا شيت — والتسعيرة من خلالنا مباشرة.';
      var lg=$('brandModalLogo');lg.src=logo;lg.alt='شعار '+name+' الرسمي';
      $('brandModalLogoName').textContent=name;
      var box=$('brandModalContent');box.replaceChildren();
      if(src){
        var clone=src.cloneNode(true);
        clone.classList.add('brand-detail-clone');clone.removeAttribute('data-brand-detail');
        var lb=clone.querySelector('.brand-logo-btn');if(lb)lb.remove();
        var sr=clone.querySelector('.sr-only-name');if(sr)sr.remove();
        box.appendChild(clone);
      }
      $('brandModalWa').href=WA+encodeURIComponent('السلام عليكم الاختيار التقني، أرغب في طلب تسعيرة عن منتجات ماركة '+name+'. سأرسل الموديل أو بيانات البئر والمدينة.');
      openModal(brandModal);
    });
  });
  $('brandCatalogBtn').addEventListener('click',function(){
    closeModal(brandModal);
    clearFilters(false);
    brandFilter.value=currentBrandKey;
    applyFilter();
    $('products').scrollIntoView({behavior:'smooth'});
  });

  /* ===== نافذة المنتج والموديلات ===== */
  var MODELS={
    submersible:[
      ['MYD Pump SP-1A · SP-2A · SP-3A','مضخة غاطسة ستانلس تايوانية خاصة بالاختيار التقني، مراحل متعددة مثل SP 1A-09 إلى SP 1A-31، مخرج ملولب R 1½ / R 2 حسب الموديل'],
      ['MYD Pump SP-5A · SP-8A · SP-9A','ستانلس ستيل بمراحل متعددة لاختيار الرفع المناسب لعمق البئر، مخارج R 2 / R 3 حسب الموديل'],
      ['MYD Pump SP-17 · SP-30 · SP-46','موديلات أكبر تدفقًا، مخارج R 3 / R 4 حسب الموديل، جداول تدفق ورفع وقدرة لكل موديل في الداتا شيت'],
      ['MYD Pump SP-60 · SP-77 · SP-95','مخارج ملولبة أو فلانشة Flange، أبعاد تشمل القطر الأقصى مع حارس الكابل Cable Guard'],
      ['MYD Pump SP-125 · SP-160 · SP-215','أكبر موديلات السلسلة، وصلات 5 inch ملولبة RP / NPT أو فلانشة Flange'],
      ['CRI Stainless Steel Series — 4 inch','غطاس ستانلس SS 304 / 316، متعدد المراحل Multistage، محبس عدم رجوع مدمج Built-in Check Valve، توصيل NEMA ومخرج NPT'],
      ['CRI Stainless Steel Series — 6 / 8 / 10 inch','ستانلس بالكامل 100% Stainless Steel، عمود SS 329 / 431، يتحمل أحمال الدفع العكسي Uptrust Loads'],
      ['CRI Silver Line Series','سلسلة غطاسات آبار ستانلس لرفع المياه الجوفية للري والإمداد'],
      ['Panelli 95 PR / PRX / PRG — 4 inch','مضخة إيطالية شعاعية وشبه محورية Radial / Semi-Axial، تدفق 1–18 m³/h'],
      ['Panelli 140 PR / PRX / PS / PSX / RX / SX — 6 inch','تدفق 6–66 m³/h، منها نسخ ستانلس للتطبيقات الأصعب'],
      ['Panelli 180 REC / RX / R / SX — 8 inch','مقاس 8 inch للآبار الأعمق والتدفقات الأعلى'],
      ['Panelli 230 SX / REC — 10 inch','مقاس 10 inch لأكبر الاحتياجات'],
      ['Panelli Aqualife Monoblock — 5 inch','وحدة مدمجة Monoblock بتدفق 2–8 m³/h ومكثف خارجي'],
      ['Panelli Solar Pump','مضخة شمسية بقدرة 0.75–10 HP بمحرك AC وإنفرتر'],
      ['VARUNA V4 Pump Set','طقم مضخة ومحرك غاطس هندي تبريد ماء Water Filled لرفع مياه الآبار'],
      ['VARUNA V4 Stainless Steel Pump Set','طقم غطاس هندي ستانلس ستيل لرفع مياه الآبار للري والإمداد'],
      ['Grundfos SP','مضخة غاطسة لرفع مياه الآبار، يُختار محركها حسب مقاس المضخة ووسط الضخ والتطبيق']
    ],
    motors:[
      ['Quadra QWX — 4 inch','إيطالي تبريد زيت Oil Filled، موصّل Plug-in، حماية IP68، عزل Class F، جسم ستانلس AISI 304، قطر أقصى 96 mm'],
      ['Quadra QWX أحادي الطور','Single Phase بقدرة 0.37–2.2 kW ‏(0.5–3 HP)، حمل محوري 2500 N، كابل 1.5 / 2.5 m حسب القدرة'],
      ['Quadra QWX ثلاثي الطور','Three Phase بقدرة 0.55–7.5 kW ‏(0.75–10 HP)، حمل محوري 4500 N من 3 kW، حرارة ماء حتى 35°C، مناسب للإنفرتر'],
      ['Quadra Q4000 — 4 inch','تبريد زيت غذائي غير سام FDA، كراسي كروية Ball Bearings، توصيل NEMA 4 inch، ملف نحاس Class F، IP68، حرارة ماء حتى 30°C'],
      ['Quadra Rewindable Water Filled — 8 inch','محركات كبيرة قابلة للف تبريد ماء، قدرات السلسلة حتى 300 kW ‏(400 HP)، نسخة PE2+PA لحرارة حتى 50°C'],
      ['MYD Motor LSM — 6 / 7 inch','محرك تركي خاص بالاختيار التقني، تبريد ماء Water Cooled، قابل للف Rewindable، IP68، قدرات ضمن 10–300 HP'],
      ['MYD Motor LSM — 8 / 10 inch','جهد ثلاثي 220/380/460/525 V، حرارة ماء حتى 50°C ‏(70°C اختياري)، تركيب رأسي أو أفقي، VFD & Soft Starter'],
      ['CRI Motor — 4 inch','تبريد زيت Oil Filled أو ماء Water Filled، غير قابل للف Non-Rewindable، جهد 220/380 V'],
      ['CRI Resin Filled — 4 / 6 inch','محركات مغلقة بالراتنج Resin Filled Encapsulated'],
      ['CRI Water Filled Rewindable — 6 / 7 / 8 / 10 / 12 inch','محركات قابلة للف تبريد ماء للمقاسات الكبيرة'],
      ['Grundfos MS402 · MS4000','محركات مغلقة بإحكام Hermetically Sealed، قطر 4 / 6 inch، قدرة ضمن 0.25–45 kW'],
      ['Grundfos MS6000 · MS6000P','حتى 45 kW، أحادي الطور بسلكين أو ثلاثة أو ثلاثي الطور Direct-on-Line / Star-Delta، خامات EN 1.4301 / 1.4401 / 1.4539'],
      ['Grundfos MMS6 · MMS8000','قابلة للف Rewindable عالية القدرة، قطر 6 / 8 / 10 / 12 inch، قدرة ضمن 5.5–250 kW'],
      ['Grundfos MMS10000 · MMS12000','حتى 250 kW للآبار العميقة، موانع تسرب SiC/SiC و Ceramic/Carbon'],
      ['Panelli Motor — 4 inch','محرك إيطالي بقدرة 0.75–10 HP'],
      ['Panelli Motor — 6 / 8 / 10 inch','قدرات 7.5–175 HP، إجمالي مدى Panelli ‏0.55–129 kW'],
      ['VARUNA Motor — 3 inch','هندي مزيت بالزيت Oil Lubricated قابل للف، أحادي الطور 0.37–1.10 kW ‏(0.5–1.5 HP)، IP58، عمق غمر أقصى 100 m']
    ],
    steel:[
      ['GGI — 1¼ و1½ و2 بوصة','مواسير حديد مجلفن، متوفرة مواسير ضغط عالٍ 40 bar'],
      ['GGI — 3 و4 بوصة','مواسير حديد مجلفن، متوفرة مواسير ضغط عالٍ 40 bar'],
      ['GGI — 5 و6 بوصة','مواسير حديد مجلفن، متوفرة مواسير ضغط عالٍ 40 bar']
    ],
    upvc:[
      ['CRI uPVC — 1 إلى 2 inch','مواسير عمود وتغليف Column & Casing Pipes هندية مع التوصيلات، طول قياسي 3 m، سن مربع Square Thread'],
      ['CRI uPVC — 2½ إلى 4 inch','فئات Standard / Elite / Heavy حسب المقاس، توصيل Coupler / Bell Mouth، جوان EPDM مانع للتسريب'],
      ['CRI uPVC — 5 إلى 6 inch · DN150','قفل PBTS يمنع فك الوصلة عند الرفع، حرارة ماء حتى 45°C، قوة شد 627 kg/cm² بمعيار ASTM D1785'],
      ['CRI uPVC DN25–150','المدى الكامل للمقاسات 1–6 inch، مقاومة للتفاعلات الكيميائية في المياه الحمضية والقلوية']
    ],
    pumps:[
      ['CRI ECP Surface Pump','مضخة طرد مركزي سطحية هندية لنقل وضخ المياه من الخزانات والشبكات، يُختار موديلها حسب التدفق والرفع'],
      ['Grundfos UPS 25-62 180','مضخة تدوير ماء ساخن للسخانات المركزية حتى 80 جالون (300 لتر)، قدرة 115W، حرارة حتى 110°C، سرعة قابلة للضبط'],
      ['Wilo-Star RS','مضخة تدوير مفردة بلا غدة Glandless، ثلاث سرعات 3 Speed Stages، توصيلات Rp ½ / Rp 1 / Rp 1½ inch، أطوال تركيب 130 / 180 mm'],
      ['Wilo-Star RSD','مضخة تدوير مزدوجة Double Pump، حرارة ماء من −10°C حتى 110°C، ماء تدفئة بمواصفة VDI 2035']
    ],
    tank:[
      ['CRI Booster Pump & Pressure Tank','مضخة تعزيز ضغط مع خزان ضغط لتقوية ضغط المياه في المنازل والمباني وتثبيته'],
      ['Grundfos Tank & Booster Pump','مضخة خزانات وتقوية ضغط Booster لرفع المياه من الخزانات الأرضية'],
      ['Wilo PB Booster Pump','مضخة تعزيز Booster لتقوية ضغط المياه من الخزانات للمنازل والمباني'],
      ['Panelli Aqualife','مضخة خزانات إيطالية ضمن وحدات Panelli المدمجة']
    ],
    cables:[
      ['كابل غاطس دائري مبروم Round Twisted Submersible Cable','متوفرة جميع أنواع الكابلات ومنها كابلات البحر الأحمر، ويُختار المقاس حسب قدرة المحرك وطول الكابل وهبوط الجهد Voltage Drop'],
      ['كابل فليكسبل آفاق العربية','ثلاثة خط شعري بجميع المقاسات'],
      ['كابل غاطس Submersible Cable','بمقاسات تناسب قدرة المحرك وعمق البئر'],
      ['لوحة تحكم مجمعة Control Panel','لوحة مجمعة حقيقية بمكوناتها لحماية المحرك والتحكم في تشغيل الغطاس'],
      ['Quadra Plug-in Cable Connector','موصّل كابل بعزل محكم عن الماء، يسهّل الفك والتركيب عند الصيانة']
    ]
  };
  var currentTitle='',currentBrand='',selectedModel='';
  function technicalDetail(){
    var parts=[];
    var city=clean($('pdCity').value,60);
    var depth=clampNumber($('pdDepth')),dynamic=clampNumber($('pdDynamic')),diameter=clampNumber($('pdDiameter')),flow=clampNumber($('pdFlow'));
    if(city)parts.push('المدينة: '+city);
    if(depth)parts.push('عمق البئر: '+fmt(depth)+' متر');
    if(dynamic)parts.push('منسوب الماء أثناء الضخ: '+fmt(dynamic)+' متر');
    if(diameter)parts.push('قطر البئر: '+fmt(diameter)+' بوصة');
    if(flow)parts.push('التدفق المطلوب: '+fmt(flow)+' م³/ساعة');
    if($('pdVoltage').value)parts.push('الجهد: '+clean($('pdVoltage').value,60));
    parts.push('نوع الطلب: '+clean($('pdRequestType').value,100));
    return parts.join(' · ');
  }
  function syncProductWa(){
    var lines=['السلام عليكم الاختيار التقني، أرغب في طلب تسعيرة فورية عن: '+currentTitle];
    if(currentBrand)lines.push('الماركة: '+currentBrand);
    if(selectedModel)lines.push('الموديل / السلسلة: '+selectedModel);
    var detail=technicalDetail();
    if(detail)lines.push(detail);
    $('pdWa').href=WA+encodeURIComponent(lines.join('\n'));
  }
  ['pdCity','pdDepth','pdDynamic','pdDiameter','pdFlow','pdVoltage','pdRequestType'].forEach(function(id){
    $(id).addEventListener('input',syncProductWa);$(id).addEventListener('change',syncProductWa);
  });
  $('pdAdd').addEventListener('click',function(){
    var title=currentTitle+(selectedModel?' — '+selectedModel:'');
    addToCart(title,technicalDetail(),$('pdAdd'));
  });
  function openProduct(card){
    currentTitle=card.getAttribute('data-title')||'';
    currentBrand=card.getAttribute('data-brand-label')||'';
    selectedModel='';
    ['pdCity','pdDepth','pdDynamic','pdDiameter','pdFlow'].forEach(function(id){$(id).value='';});
    $('pdVoltage').value='';$('pdRequestType').selectedIndex=0;
    $('pdTitle').textContent=currentTitle;
    $('pdBrand').textContent=currentBrand;
    var desc=card.querySelector('.bd > p');
    $('pdDesc').textContent=desc?desc.textContent.trim():'';
    var img=card.querySelector('.ph-btn img');
    var pdImg=$('pdImg');pdImg.src=img?img.getAttribute('src'):'';pdImg.alt=img?img.alt:currentTitle;
    var tbody=$('pdSpecs');tbody.replaceChildren();
    all('.spec-list li',card).forEach(function(li){
      var text=li.textContent.replace(/\s+/g,' ').trim();
      var idx=text.indexOf(':');
      var tr=document.createElement('tr');
      var th=document.createElement('th');th.textContent=idx>0?text.slice(0,idx):'مواصفة';
      var td=document.createElement('td');td.textContent=idx>0?text.slice(idx+1).trim():text;
      tr.appendChild(th);tr.appendChild(td);tbody.appendChild(tr);
    });
    var cat=card.getAttribute('data-model-cat');
    var match=card.getAttribute('data-model-match')||'';
    var models=(MODELS[cat]||[]).filter(function(m){return !match || m[0].indexOf(match)!==-1;});
    if(!models.length)models=MODELS[cat]||[];
    var mt=$('pdModels');mt.replaceChildren();
    models.forEach(function(m){
      var tr=document.createElement('tr');
      var td1=document.createElement('td');td1.textContent=m[0];
      var td2=document.createElement('td');td2.textContent=m[1];
      var td3=document.createElement('td');
      var actions=document.createElement('div');actions.className='model-actions';
      var pick=document.createElement('button');pick.type='button';pick.className='model-pick';pick.textContent='اختيار';
      var add=document.createElement('button');add.type='button';add.className='model-add';add.textContent='أضف للطلب';
      pick.addEventListener('click',function(){
        all('tr',mt).forEach(function(r){r.classList.remove('selected');var b=r.querySelector('.model-pick');if(b)b.textContent='اختيار';});
        tr.classList.add('selected');pick.textContent='✓ مختار';selectedModel=m[0];syncProductWa();
      });
      add.addEventListener('click',function(){
        selectedModel=m[0];
        all('tr',mt).forEach(function(r){r.classList.remove('selected');var b=r.querySelector('.model-pick');if(b)b.textContent='اختيار';});
        tr.classList.add('selected');pick.textContent='✓ مختار';syncProductWa();
        addToCart(currentTitle+' — '+m[0],technicalDetail(),add);
      });
      actions.appendChild(pick);actions.appendChild(add);td3.appendChild(actions);
      tr.appendChild(td1);tr.appendChild(td2);tr.appendChild(td3);mt.appendChild(tr);
    });
    syncProductWa();openModal(productModal);
  }
  cards.forEach(function(card){
    all('.details-btn,.details-trigger',card).forEach(function(btn){
      btn.addEventListener('click',function(){openProduct(card);});
    });
  });

  /* ===== دليل اختيار الغطاس ===== */
  var pfIds=['pfUse','pfCity','pfDepth','pfDynamic','pfFlow','pfDelivery','pfDiameter','pfPower','pfNotes'];
  function updateSelector(){
    var depth=clampNumber($('pfDepth')),dynamic=clampNumber($('pfDynamic')),flow=clampNumber($('pfFlow')),delivery=clampNumber($('pfDelivery')),diameter=clampNumber($('pfDiameter'));
    var base=dynamic||depth,head=base?(base+delivery)*1.1:0;
    $('pfHead').textContent=head?fmt(head):'—';
    $('pfFlowOut').textContent=flow?fmt(flow)+' م³/ساعة':'—';
    if(dynamic&&depth&&dynamic>depth)$('pfBasis').textContent='تنبيه: منسوب الضخ أكبر من عمق البئر — راجع الرقمين';
    else $('pfBasis').textContent=dynamic?'منسوب الماء أثناء الضخ + التسليم + 10% فواقد':(depth?'عمق البئر مؤقتًا — يفضّل منسوب الماء أثناء الضخ':'أدخل منسوب الماء أثناء الضخ');
    var lines=['السلام عليكم الاختيار التقني، أرغب في طلب تسعيرة منظمة لغطاس أو منظومة بئر:','نوع الاستخدام: '+clean($('pfUse').value,80)];
    var city=clean($('pfCity').value,60);if(city)lines.push('المدينة / الموقع: '+city);
    if(depth)lines.push('عمق البئر الكلي: '+fmt(depth)+' متر');
    if(dynamic)lines.push('منسوب الماء أثناء الضخ: '+fmt(dynamic)+' متر');
    if(flow)lines.push('التدفق المطلوب: '+fmt(flow)+' م³/ساعة');
    if(delivery)lines.push('ارتفاع التسليم فوق سطح الأرض: '+fmt(delivery)+' متر');
    if(diameter)lines.push('قطر البئر: '+fmt(diameter)+' بوصة');
    lines.push('الكهرباء المتاحة: '+clean($('pfPower').value,80));
    if(head)lines.push('الرفع الكلي التقديري: '+fmt(head)+' متر تقريبًا');
    var notes=clean($('pfNotes').value,500);if(notes)lines.push('تفاصيل إضافية: '+notes);
    if($('pfUse').value.indexOf('استبدال')!==-1)lines.push('سأرفق صورة لوحة البيانات Nameplate في المحادثة.');
    $('pfWa').href=WA+encodeURIComponent(lines.join('\n'));
  }
  pfIds.forEach(function(id){$(id).addEventListener('input',updateSelector);$(id).addEventListener('change',updateSelector);});
  $('pumpForm').addEventListener('submit',function(e){e.preventDefault();updateSelector();});
  updateSelector();

  /* ===== الأسئلة الشائعة ===== */
  var faqItems=all('.faq details');
  function syncFaq(){faqItems.forEach(function(d){var sm=d.querySelector('summary');if(sm)sm.setAttribute('aria-expanded',d.open?'true':'false');});}
  faqItems.forEach(function(d){
    var sm=d.querySelector('summary');if(sm)sm.setAttribute('aria-expanded','false');
    d.addEventListener('toggle',function(){
      if(d.open)faqItems.forEach(function(o){if(o!==d)o.open=false;});
      syncFaq();
    });
  });
})();

(function(){
'use strict';
function openPrivacy(){var sec=document.getElementById('privacy');if(sec){sec.hidden=false;sec.scrollIntoView({behavior:'smooth',block:'start'});}}
Array.prototype.forEach.call(document.querySelectorAll('[data-privacy-link]'),function(a){
  a.addEventListener('click',function(e){e.preventDefault();openPrivacy();try{history.replaceState(null,'','#privacy');}catch(err){}});
});
if(location.hash==='#privacy'){var ps=document.getElementById('privacy');if(ps)ps.hidden=false;}
})();

/* حماية الصور من الحفظ العادي بالزر الأيمن والسحب واللمس المطوّل */
(function(){
'use strict';
function protectImg(img){img.setAttribute('draggable','false');}
Array.prototype.forEach.call(document.querySelectorAll('img'),protectImg);
if(window.MutationObserver){
  new MutationObserver(function(muts){
    muts.forEach(function(m){
      Array.prototype.forEach.call(m.addedNodes,function(n){
        if(n.nodeType!==1)return;
        if(n.tagName==='IMG')protectImg(n);
        if(n.querySelectorAll)Array.prototype.forEach.call(n.querySelectorAll('img'),protectImg);
      });
    });
  }).observe(document.documentElement,{childList:true,subtree:true});
}
function onImage(e){
  var t=e.target;
  return t&&t.closest&&t.closest('img,.ph-btn,.hero-img,.logo-plate,.brand-logo-btn');
}
document.addEventListener('contextmenu',function(e){if(onImage(e))e.preventDefault();});
document.addEventListener('dragstart',function(e){if(onImage(e))e.preventDefault();});
document.addEventListener('selectstart',function(e){if(onImage(e))e.preventDefault();});
})();
