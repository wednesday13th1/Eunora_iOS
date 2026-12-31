// Run with NODE_PATH pointing to a directory containing react, react-dom, esbuild and sharp.
// Sources must be the recorded Frontend revision. No network or production writes.
const fs = require('fs'), path = require('path');
process.chdir(path.resolve(__dirname, '..'));
const { transformSync } = require('esbuild');
const React = require('react');
const { renderToStaticMarkup } = require('react-dom/server');
const sharp = require('sharp');
const root = process.argv[2];
if (!root) throw Error('Usage: node scripts/sync-web-assets.cjs FRONTEND_CHECKOUT');
const src = fs.readFileSync(path.join(root,'src/App.tsx'),'utf8');
const out = path.resolve('Eunora/Resources');
function run(code) { const js=transformSync(code,{loader:'tsx',format:'cjs',jsx:'transform'}).code; const m={exports:{}}; new Function('require','module','exports',js)(require,m,m.exports); return m.exports; }
function declaration(name,end) { return src.slice(src.indexOf('const '+name+' ='),src.indexOf(end,src.indexOf('const '+name+' ='))); }
const anchor='data:image/png;base64,'+fs.readFileSync(path.join(root,'src/imports/AnchorImage.png')).toString('base64');
const a = src.slice(src.indexOf('function AvatarSVG('),src.indexOf('// ── Cabin Interior SVG'));
const pre = a.slice(0,a.indexOf('  return ('));
const parts = Object.fromEntries([...a.matchAll(/\{\/\* ([^*]+) \*\/\}([\s\S]*?)(?=\{\/\*|    <\/svg>)/g)].map(m=>[m[1],m[2]]));
async function image(name,markup,width) { await sharp(Buffer.from(markup)).resize({width}).png().toFile(path.join(out,name+'.png')); }
async function layer(name,keys,props) { const code='const React=require("react"); const AnchorImage='+JSON.stringify(anchor)+'; '+pre+'return (<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 160 195">'+keys.map(k=>parts[k]).join('')+'</svg>); } module.exports=AvatarSVG;'; await image(name,renderToStaticMarkup(React.createElement(run(code),props)),480); }
(async()=>{
for(const hat of ['sailor','beanie','flower','captain']) await layer('avatar-hat-'+hat,['HAT'],{hat});
for(const jacket of ['stripes','pink','mint','navy']) await layer('avatar-jacket-'+jacket,['shadow','legs','body','arms'],{jacket});
await layer('avatar-head',['neck','head','hair','eyes','nose + smile','blush'],{});
for(const accessory of ['telescope','compass','necklace']) await layer('avatar-accessory-'+accessory,['ACCESSORY'],{accessory});
for(const aura of ['sparkle','ocean','cozy']) await layer('avatar-aura-'+aura,['aura'],{aura});
for(const companion of ['kitten','corgi','turtle','octopus']) await layer('avatar-companion-'+companion,['COMPANION'],{companion});
const cabin=src.slice(src.indexOf('function CabinInteriorSVG('),src.indexOf('// ── Sailor Customization Section'));
const cp=Object.fromEntries([...cabin.matchAll(/\{\/\* ([^*]+) \*\/\}([\s\S]*?)(?=\{\/\*|    <\/svg>)/g)].map(m=>[m[1],m[2]]));
for(const [id,key] of Object.entries({base:'wooden walls',floor:'floor',porthole:'porthole',lights:'string lights',map:'map poster',shelf:'bookshelf',couch:'couch',teaset:'tea set',plant:'plant',lantern:'lantern'})) {
const code='const React=require("react"); module.exports=({placed})=><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 460 200">'+cp[key]+'</svg>';
await image('cabin-'+id,renderToStaticMarkup(React.createElement(run(code),{placed:[id]})),1380);
}
const bottle=src.slice(src.indexOf('function CorkSVG('),src.indexOf('type BottlePhase'));
const bm=run('const React=require("react");'+bottle+'module.exports={CorkSVG,BottleBodySVG};');
await image('bottle-cork',renderToStaticMarkup(React.createElement(bm.CorkSVG,{})),60);
for(const [i,color] of ['#4e7d70','#3d6878','#4a6875','#7d6040','#3d6880','#4a5878'].entries()) await image('bottle-'+(i+1),renderToStaticMarkup(React.createElement(bm.BottleBodySVG,{color,id:i})),192);
const letters=run(declaration('LETTERS','const RESOURCES')+'module.exports=LETTERS;');
fs.writeFileSync(path.join(out,'letters.json'),JSON.stringify(letters,null,2));
// Preserve the original import canvases, including transparency.
for(const name of fs.readdirSync(path.join(root,'src/imports'))) if(name.endsWith('.png')) fs.copyFileSync(path.join(root,'src/imports',name),path.join(out,name));
console.log('Generated exact SVG layers and copied Web artwork.');
})().catch(e=>{console.error(e);process.exit(1)});
// Data keeps Web IDs and source text; no manually maintained duplicate catalog.
const imported = [...src.matchAll(/import (\w+) from '\.\/imports\/([^']+)'/g)].map(m=>'const '+m[1]+'='+JSON.stringify(m[2].replace(/\.png$/, ''))+';').join('\n');
const stub='const React=require("react"); const ArtIcon=()=>null; '+imported;
const cats=run(stub+declaration('QUEST_CATS','const ALL_QUESTS')+'module.exports=QUEST_CATS;');
const options=run(stub+declaration('AVATAR_OPTIONS','const NEXT_REWARDS')+'module.exports={avatar:AVATAR_OPTIONS,decor:CABIN_DECOR};');
fs.writeFileSync(path.join(out,'next-rewards.json'),JSON.stringify(run(declaration('NEXT_REWARDS','// ── Anorexia information')+'module.exports=NEXT_REWARDS;').sort((a,b)=>a.cost-b.cost),null,2));
const dests=run(stub+'function DestPic(){};'+declaration('DESTINATIONS','// ── Quest data')+'module.exports=DESTINATIONS;');
const daily=fs.readFileSync(path.join(root,'src/dailyQuests.ts'),'utf8');
const extras=run(daily.slice(daily.indexOf('export const EXTRA_QUESTS'),daily.indexOf('function hash')).replace('export const','const')+'module.exports=EXTRA_QUESTS;');
const catalog={categories:cats.map(c=>({id:c.id,label:c.label,detail:c.desc,asset:{anchor:'Anchor',wave:'Wave',crew:'chatbubble',nourish:'Leaf',harbor:'Lantern',treasure:'Map'}[c.id],quests:[...c.quests,...extras[c.id]]})),avatar:Object.fromEntries(Object.entries(options.avatar).map(([k,v])=>[k,v.map(({id,label,cost})=>({id,label,cost}))])),decor:options.decor.map(({id,label,cost})=>({id,label,cost})),destinations:dests.map(({id,label,tagline,flag,color,accent})=>({id,label,tagline,asset:flag.props.src,color,accent}))};
fs.writeFileSync(path.join(out,'catalog.json'),JSON.stringify(catalog,null,2));
const info=run(stub+declaration('ANOREXIA_INFO','// ── Self-check quiz')+'module.exports=ANOREXIA_INFO;').map(({icon,...x})=>x);
const questions=run(declaration('QUIZ_QUESTIONS','// ── SVG Helpers')+'module.exports=QUIZ_QUESTIONS;');
const resources=run(stub+declaration('RESOURCES','// ── Sailor Customization data')+'module.exports=RESOURCES;').map(({icon,...x})=>x);
fs.writeFileSync(path.join(out,'lighthouse.json'),JSON.stringify({info,questions,resources},null,2));
const rotation=run('const EXTRA_QUESTS='+JSON.stringify(extras)+';'+daily.slice(daily.indexOf('function hash'))+'\nmodule.exports=pickDaily;');
const fixtureDays=['2024-02-29','2026-12-22','2026-12-23','2026-12-24','2026-12-25','2027-01-01'];
fs.mkdirSync('EunoraTests/Fixtures',{recursive:true});
fs.writeFileSync('EunoraTests/Fixtures/web-rotation.json',JSON.stringify(fixtureDays.map(day=>({day,categories:rotation(day,cats).map(c=>({id:c.id,quests:c.quests.map(q=>q.id)}))})),null,2));
const boxes=run(src.slice(src.indexOf('const DEST_BOX:'),src.indexOf('// Draws a destination picture'))+'module.exports=DEST_BOX;');
(async()=>{
for(const d of catalog.destinations) {
 const [w,h,l,t,r,b]=boxes[d.id];
 await sharp(path.join(root,'src/imports',d.asset+'.png')).extract({left:l,top:t,width:r-l,height:b-t}).png().toFile(path.join(out,'destination-'+d.id+'.png'));
 d.asset='destination-'+d.id;
}
fs.writeFileSync(path.join(out,'catalog.json'),JSON.stringify(catalog,null,2));
})().catch(e=>{console.error(e);process.exitCode=1});
const gm=fs.readFileSync(path.join(root,'src/GumballMachine.tsx'),'utf8');
const gmConsts=gm.slice(gm.indexOf('const BALL_COLORS'),gm.indexOf('type Phase'));
let gmSVG=gm.slice(gm.indexOf('      <svg'),gm.indexOf('      </svg>')+'      </svg>'.length);
const dial=gmSVG.match(/<g className="gm-dial">[\s\S]*?<\/g>/)[0];
const balls=gmSVG.match(/<g clipPath="url\(#gm-glass\)">[\s\S]*?<\/g>\s*\)\)}\s*<\/g>/)[0];
const gWrap=jsx=>'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 280"><defs><clipPath id="gm-glass"><circle cx="100" cy="88" r="60" /></clipPath></defs>'+jsx+'</svg>';
const gmPrefix='const React=require("react");'+gmConsts+'const phase="idle",t=x=>x,roll=()=>{},openBall=()=>{},color="#f4a6a0";';
(async()=>{
for(const [name,jsx] of [['base',gmSVG.replace(dial,'').replace(balls,'')],['dial',gWrap(dial)],['balls',gWrap(balls)]]) {
 const component=run(gmPrefix+'module.exports=()=>('+jsx+');');
 await image('gumball-'+name,renderToStaticMarkup(React.createElement(component)),570);
}
})().catch(e=>{console.error(e);process.exitCode=1});
const bonus=fs.readFileSync(path.join(root,'src/bonusChallenges.ts'),'utf8');
const bonusMatch=bonus.match(/const BUILT_IN_CHALLENGES[^=]*=\s*(\[[\s\S]*?\n\])/);
if(bonusMatch) fs.writeFileSync(path.join(out,'bonus.json'),JSON.stringify(run('const BUILTIN='+bonusMatch[1]+'.map((body,i)=>({id:`built-in-${i}`,body}));module.exports=BUILTIN;'),null,2));
for(const language of ['ja','es','fr','zh','ko']) {
 const file=fs.readFileSync(path.join(root,'src/i18n',language+'.ts'),'utf8');
 const dictionary=run(file+'\nmodule.exports='+language+';');
 const folder=path.resolve('Eunora',language+'.lproj'); fs.mkdirSync(folder,{recursive:true});
 const lines=[];
 for(const [key,value] of Object.entries(dictionary)) {
  const plain=value.replace(/<\/?[ib]>/g,'');
  lines.push(JSON.stringify(key)+' = '+JSON.stringify(plain)+';');
  if(key.toUpperCase()!==key) lines.push(JSON.stringify(key.toUpperCase())+' = '+JSON.stringify(plain.toUpperCase())+';');
 }
 fs.writeFileSync(path.join(folder,'Localizable.strings'),lines.join('\n'));
}
const icons=fs.readFileSync(path.join(root,'src/icons.tsx'),'utf8');
const globalMatch=icons.match(/global: \{ src: \w+, w: \d+, h: \d+, box: \[([^\]]+)\]/);
const helpStart=src.indexOf("{name:'Alliance for Eating Disorders', sub:");
const helpEnd=src.indexOf('].map((h,i)',helpStart);
const help=run(stub+'const TrimImg=()=>null;const HELPLINES=['+src.slice(helpStart,helpEnd)+'];module.exports=HELPLINES;').map(({icon,...x})=>x);
const lighthouse=JSON.parse(fs.readFileSync(path.join(out,'lighthouse.json'),'utf8')); lighthouse.helplines=help;
fs.writeFileSync(path.join(out,'lighthouse.json'),JSON.stringify(lighthouse,null,2));
const lighthouseSVG=src.slice(src.indexOf('function LighthouseSVG()'),src.indexOf('// ── Confetti'));
(async()=>{ const component=run('const React=require("react");'+lighthouseSVG+'module.exports=LighthouseSVG;'); await image('lighthouse',renderToStaticMarkup(React.createElement(component)),240); })();
const iconImports=[...icons.matchAll(/import (\w+) from '\.\/imports\/([^']+)'/g)].map(m=>'const '+m[1]+'='+JSON.stringify(m[2])+';').join('\n');
const pics=run(iconImports+icons.slice(icons.indexOf('const PICS:'),icons.indexOf('// Small drawn faces'))+'module.exports=PICS;');
(async()=>{
 for(const [name,pic] of Object.entries(pics)) {
  const [l,t,r,b]=pic.box;
  await sharp(path.join(root,'src/imports',pic.src)).extract({left:l,top:t,width:r-l,height:b-t}).png().toFile(path.join(out,'icon-'+name+'.png'));
 }
})();

const english=path.resolve('Eunora/en.lproj'); fs.mkdirSync(english,{recursive:true});
fs.writeFileSync(path.join(english,'Localizable.strings'),'/* English source strings are their own fallback. */\n');
const aboutFile=path.join(root,'src/about.ts');
if(fs.existsSync(aboutFile)) {
 const about=run(fs.readFileSync(aboutFile,'utf8')+'\nmodule.exports={about:ABOUT,privacy:PRIVACY,terms:TERMS,rules:RULES};');
 fs.writeFileSync(path.join(out,'information.json'),JSON.stringify(about,null,2));
 const extrasFile=fs.readFileSync(path.join(root,'src/Extras.tsx'),'utf8');
 const familySource=extrasFile.slice(extrasFile.indexOf('export function FamilyGuide'),extrasFile.indexOf('/* ── About and Privacy'));
 const blocks=[...familySource.matchAll(/\{block\(('[^']*'),\s*(\[[\s\S]*?\n      \])\)\}/g)].map(m=>run('module.exports={title:'+m[1]+',items:'+m[2]+'};'));
 const paragraphs=[...familySource.matchAll(/<p[^>]*>\{t\(('(?:[^'\\]|\\.)*')\)\}<\/p>/g)].map(m=>run('module.exports='+m[1]+';'));
 if(blocks.length!==3 || paragraphs.length!==2) throw Error('Family guide structure changed; inspect source before regenerating.');
 fs.writeFileSync(path.join(out,'family.json'),JSON.stringify({intro:paragraphs[0],blocks,footer:paragraphs[1]},null,2));
}
