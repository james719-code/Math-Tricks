// Port of the trick engine from the original single-page trainer.
// 102 tricks: each has a rule and a generator that returns a fresh problem
// with its worked steps. The Flutter app has a line-for-line Dart port in
// mobile/lib/engine/tricks.dart; keep the two in step.
/* eslint-disable */
export type Problem = { q: string; ans: number; steps: string[] }
export type Trick = { cat: string; id: string; name: string; rule: string; gen: () => Problem }

const r=(a:number,b:number):number=>a+Math.floor(Math.random()*(b-a+1));
const pick=<T,>(a:T[]):T=>a[Math.floor(Math.random()*a.length)];
const nz=(a:number,b:number):number=>{let v:number;do v=r(a,b);while(v%10===0);return v};
export const fmt=(n:number):string=>Number.isInteger(n)?String(n):String(+n.toFixed(4));
const p2=(n:number)=>String(n).padStart(2,'0');
const SUP=(n:number)=>String(n).split('').map(c=>'⁰¹²³⁴⁵⁶⁷⁸⁹'[+c]).join('');

export const MUL='Multiplication',DIV='Division',SQ='Squares',PR='Powers and roots',PC='Percentages',AS='Add and subtract';
export const T:Trick[]=[];
const add=(cat:string,id:string,name:string,rule:string,gen:()=>Problem)=>T.push({cat,id,name,rule,gen});
const mul=(N:number,rule:string,lo:number,hi:number,steps:(n:number,a:number)=>string[],mk?:()=>number)=>add(MUL,'x'+String(N).replace('.','_'),`Multiply by ${N}`,rule,()=>{const n=mk?mk():r(lo,hi),ans=+(n*N).toFixed(6);return{q:`${n} × ${N}`,ans,steps:steps(n,ans)}});
const dv=(N:number,rule:string,mk:()=>number,steps:(n:number,a:number)=>string[])=>add(DIV,'d'+String(N).replace('.','_'),`Divide by ${N}`,rule,()=>{const n=mk(),ans=+(n/N).toFixed(6);return{q:`${n} ÷ ${N}`,ans,steps:steps(n,ans)}});
const q4=()=>Math.random()<.7?4*r(3,40):r(10,99);

/* ---------- multiplication ---------- */
mul(2,'Double each place value separately, then add the pieces.',0,0,(n,a)=>{const parts=[Math.floor(n/100)*100,Math.floor(n%100/10)*10,n%10].filter(Boolean);return[`Split: ${n} = ${parts.join(' + ')}`,`Double each: ${parts.map(p=>2*p).join(' + ')}`,`= ${a}`]},()=>nz(26,499));
mul(3,'Double the number, then add it once more.',14,199,(n,a)=>[`${n} × 2 = ${2*n}`,`${2*n} + ${n} = ${a}`]);
mul(4,'Double it, then double again.',13,299,(n,a)=>[`Double: ${2*n}`,`Double again: ${a}`]);
mul(5,'Times 5 is half of times 10. Halve the number, then add a zero.',14,998,(n,a)=>[`Halve ${n}: ${fmt(n/2)}`,`× 10 = ${a}`]);
mul(6,'Times 5 (half of times 10), then add the number once.',12,199,(n,a)=>[`${n} × 5 = ${5*n} (half of ${10*n})`,`${5*n} + ${n} = ${a}`]);
mul(7,'Times 5 plus times 2.',12,99,(n,a)=>[`${n} × 5 = ${5*n}`,`${n} × 2 = ${2*n}`,`${5*n} + ${2*n} = ${a}`]);
mul(8,'Double three times.',12,199,(n,a)=>[`Double: ${2*n}`,`Double: ${4*n}`,`Double: ${a}`]);
mul(9,'Times 10, minus the number once.',13,199,(n,a)=>[`${n} × 10 = ${10*n}`,`${10*n} − ${n} = ${a}`]);
add(MUL,'x11','Multiply by 11','Split the two digits apart and drop their sum in the middle. Carry if the sum is 10 or more.',()=>{const a=r(12,99),t=Math.floor(a/10),u=a%10,s=t+u,ans=a*11;return{q:`${a} × 11`,ans,steps:[`Split ${a} into ${t} _ ${u}`,`Add the digits: ${t} + ${u} = ${s}`,s<10?`Put ${s} in the middle: ${t}${s}${u}`:`${s} is two digits: keep ${s%10} in the middle, carry 1 to make ${t+1}`,`= ${ans}`]}});
for(const k of [2,3,4])mul(10+k,`Times 10, plus times ${k}.`,11,99,(n,a)=>[`${n} × 10 = ${10*n}`,`${n} × ${k} = ${k*n}`,`${10*n} + ${k*n} = ${a}`]);
mul(15,'Times 10, then add half of that again.',6,80,(n,a)=>[`${n} × 10 = ${10*n}`,`Half of ${10*n} is ${5*n}`,`${10*n} + ${5*n} = ${a}`]);
for(const k of [6,7])mul(10+k,`Times 10, plus times ${k}.`,11,99,(n,a)=>[`${n} × 10 = ${10*n}`,`${n} × ${k} = ${k*n}`,`${10*n} + ${k*n} = ${a}`]);
mul(18,'Times 20, minus times 2.',11,99,(n,a)=>[`${n} × 20 = ${20*n} (double, add a zero)`,`${n} × 2 = ${2*n}`,`${20*n} − ${2*n} = ${a}`]);
mul(19,'Times 20, minus the number once.',11,99,(n,a)=>[`${n} × 20 = ${20*n} (double, add a zero)`,`${20*n} − ${n} = ${a}`]);
mul(20,'Double it, then add a zero.',12,499,(n,a)=>[`Double ${n}: ${2*n}`,`Add a zero: ${a}`]);
add(MUL,'x25','Multiply by 25','25 is a quarter of 100. Divide by 4, then multiply by 100. Each leftover is worth 25.',()=>{const n=Math.random()<.7?4*r(3,40):(()=>{let v;do v=r(5,99);while(v%4===0);return v})();const q=Math.floor(n/4),m=n%4,ans=n*25;const st:string[]=[m?`${n} ÷ 4 = ${q} remainder ${m}`:`${n} ÷ 4 = ${q}`,`${q} × 100 = ${q*100}`];if(m)st.push(`Each leftover is 25: ${m} × 25 = ${m*25}`,`${q*100} + ${m*25} = ${ans}`);else st.push(`= ${ans}`);return{q:`${n} × 25`,ans,steps:st}});
mul(50,'Halve it, then multiply by 100.',12,198,(n,a)=>[`Half of ${n} = ${fmt(n/2)}`,`× 100 = ${a}`]);
mul(75,'Times 100, minus a quarter of that.',0,0,(n,a)=>[`${n} × 100 = ${100*n}`,`A quarter of that is ${25*n}`,`${100*n} − ${25*n} = ${a}`],()=>4*r(2,30));
mul(99,'Times 100, minus the number once.',12,99,(n,a)=>[`${n} × 100 = ${100*n}`,`${100*n} − ${n} = ${a}`]);
mul(125,'125 is an eighth of 1000. Halve three times, then multiply by 1000.',0,0,(n,a)=>[`${n} ÷ 8 = ${fmt(n/8)} (halve three times)`,`× 1000 = ${a}`],()=>Math.random()<.75?8*r(2,30):r(10,99));
mul(250,'250 is a quarter of 1000. Halve twice, then multiply by 1000.',0,0,(n,a)=>[`${n} ÷ 4 = ${fmt(n/4)}`,`× 1000 = ${a}`],q4);
mul(500,'Halve it, then multiply by 1000.',12,198,(n,a)=>[`Half of ${n} = ${fmt(n/2)}`,`× 1000 = ${a}`]);
mul(750,'Times 1000, minus a quarter of that.',0,0,(n,a)=>[`${n} × 1000 = ${1000*n}`,`A quarter of that is ${250*n}`,`${1000*n} − ${250*n} = ${a}`],()=>4*r(2,25));
mul(999,'Times 1000, minus the number once.',12,999,(n,a)=>[`${n} × 1000 = ${1000*n}`,`${1000*n} − ${n} = ${a}`]);
mul(0.2,'Times 0.2 is double, then divide by 10.',12,499,(n,a)=>[`Double ${n}: ${2*n}`,`÷ 10 = ${fmt(a)}`]);
mul(0.25,'Times 0.25 is a quarter: halve twice.',12,400,(n,a)=>[`Half: ${fmt(n/2)}`,`Half again: ${fmt(a)}`]);
mul(0.5,'Times 0.5 is just half.',13,499,(n,a)=>[`Half of ${n} = ${fmt(a)}`]);
add(MUL,'teens','Multiply numbers 11–19','Add the units of one to the other number, times 10, then add units × units.',()=>{const a=r(11,19),b=r(11,19),s=a+b%10,ans=a*b;return{q:`${a} × ${b}`,ans,steps:[`${a} + ${b%10} = ${s}`,`× 10 = ${s*10}`,`Units × units: ${a%10} × ${b%10} = ${(a%10)*(b%10)}`,`${s*10} + ${(a%10)*(b%10)} = ${ans}`]}});
add(MUL,'end1','Two numbers ending in 1','Tens × tens gives hundreds, tens + tens gives tens, and the last digit is 1.',()=>{const x=r(2,9),y=r(2,9),a=10*x+1,b=10*y+1,ans=a*b;return{q:`${a} × ${b}`,ans,steps:[`Tens × tens: ${x} × ${y} = ${x*y} → ${x*y*100}`,`Tens + tens: ${x} + ${y} = ${x+y} → ${(x+y)*10}`,`Units: 1 × 1 = 1`,`${x*y*100} + ${(x+y)*10} + 1 = ${ans}`]}});
add(MUL,'sameT','Same tens digit','Add the units of one to the other number, multiply by the round tens, then add units × units.',()=>{const t=r(1,9),u=r(1,9),v=r(1,9),a=10*t+u,b=10*t+v,ans=a*b;return{q:`${a} × ${b}`,ans,steps:[`${a} + ${v} = ${a+v}`,`× ${10*t} = ${(a+v)*10*t}`,`Units × units: ${u} × ${v} = ${u*v}`,`${(a+v)*10*t} + ${u*v} = ${ans}`]}});
add(MUL,'same10','Same tens, units make 10','For pairs like 43 × 47: tens × (tens + 1), then write units × units as two digits.',()=>{const t=r(1,9),u=r(1,9),v=10-u,a=10*t+u,b=10*t+v,ans=a*b;return{q:`${a} × ${b}`,ans,steps:[`Same tens (${t}), units add to 10 (${u} + ${v})`,`${t} × ${t+1} = ${t*(t+1)}`,`${u} × ${v} = ${p2(u*v)}`,`Join: ${ans}`]}});
add(MUL,'diffsq','Equal distance from a round number','For pairs like 48 × 52: square the middle, subtract the square of the distance.',()=>{const m=10*r(2,9),d=r(1,6),a=m-d,b=m+d,ans=a*b;return{q:`${a} × ${b}`,ans,steps:[`Both are ${d} away from ${m}`,`${m}² = ${m*m}`,`${d}² = ${d*d}`,`${m*m} − ${d*d} = ${ans}`]}});
add(MUL,'near100','Two numbers near 100','Find how far each is below 100. Cross-subtract for the hundreds, multiply the gaps for the rest.',()=>{const a=r(88,99),b=r(91,99),da=100-a,db=100-b,left=a-db,right=da*db,ans=a*b;return{q:`${a} × ${b}`,ans,steps:[`Gaps below 100: ${a} → ${da}, ${b} → ${db}`,`Cross-subtract: ${a} − ${db} = ${left}`,`Multiply the gaps: ${da} × ${db} = ${right}`,right<100?`Join as ${left} | ${p2(right)} = ${ans}`:`${right} spills over: ${left}00 + ${right} = ${ans}`]}});
add(MUL,'cross','Any 2-digit × 2-digit','Vertically and crosswise: units × units, then the two cross products, then tens × tens, carrying as you go.',()=>{const a=r(12,49),b=r(12,49),a1=Math.floor(a/10),a0=a%10,b1=Math.floor(b/10),b0=b%10,R=a0*b0,c1=Math.floor(R/10),M=a1*b0+a0*b1+c1,c2=Math.floor(M/10),L=a1*b1+c2,ans=a*b;return{q:`${a} × ${b}`,ans,steps:[`Units: ${a0} × ${b0} = ${R} → write ${R%10}${c1?`, carry ${c1}`:''}`,`Cross: ${a1}×${b0} + ${a0}×${b1}${c1?` + ${c1}`:''} = ${M} → write ${M%10}${c2?`, carry ${c2}`:''}`,`Tens: ${a1} × ${b1}${c2?` + ${c2}`:''} = ${L}`,`Read it off: ${ans}`]}});

/* ---------- division ---------- */
dv(2,'Split into parts that halve easily, halve each, then add.',()=>2*r(13,499),(n,a)=>{const big=n>=200?Math.floor(n/200)*200:Math.floor(n/20)*20,rest=n-big;return rest?[`${n} = ${big} + ${rest}`,`Halves: ${big/2} + ${rest/2}`,`= ${a}`]:[`Half of ${n} = ${a}`]});
const splitDiv=(k:number)=>(n:number,a:number)=>{const big=Math.floor(n/(10*k))*10*k,rest=n-big;return rest?[`${n} = ${big} + ${rest}`,`${big} ÷ ${k} = ${big/k}`,`${rest} ÷ ${k} = ${rest/k}`,`${big/k} + ${rest/k} = ${a}`]:[`${n} = ${n/10} × 10`,`${n/10} ÷ ${k} = ${n/(10*k)}`,`× 10 = ${a}`]};
dv(3,'Break it into parts that 3 goes into, divide each, then add.',()=>3*r(12,140),splitDiv(3));
dv(4,'Halve it, then halve again.',()=>4*r(13,249),(n,a)=>[`Half: ${n/2}`,`Half again: ${a}`]);
dv(5,'Dividing by 5 is doubling, then dividing by 10.',()=>r(13,499),(n,a)=>[`Double ${n}: ${2*n}`,`÷ 10 = ${fmt(a)}`]);
dv(6,'Halve it, then divide by 3.',()=>6*r(12,99),(n,a)=>[`Half: ${n/2}`,`${n/2} ÷ 3 = ${a}`]);
dv(7,'Break it into parts that 7 goes into, divide each, then add.',()=>7*r(12,140),splitDiv(7));
dv(8,'Halve three times.',()=>8*r(12,124),(n,a)=>[`Half: ${n/2}`,`Half: ${n/4}`,`Half: ${a}`]);
dv(9,'Divide by 3, then by 3 again.',()=>9*r(12,111),(n,a)=>[`${n} ÷ 3 = ${n/3}`,`${n/3} ÷ 3 = ${a}`]);
dv(15,'Double it, divide by 3, then divide by 10.',()=>15*r(4,66),(n,a)=>[`Double ${n}: ${2*n}`,`${2*n} ÷ 3 = ${2*n/3}`,`÷ 10 = ${a}`]);
dv(20,'Halve it, then divide by 10.',()=>Math.random()<.6?20*r(2,49):r(30,999),(n,a)=>[`Half of ${n} = ${fmt(n/2)}`,`÷ 10 = ${fmt(a)}`]);
dv(25,'Multiply by 4, then divide by 100.',()=>r(30,999),(n,a)=>[`${n} × 4 = ${4*n}`,`÷ 100 = ${fmt(a)}`]);
dv(40,'Halve twice, then divide by 10.',()=>Math.random()<.6?40*r(2,24):10*r(3,99),(n,a)=>[`Quarter of ${n} = ${fmt(n/4)}`,`÷ 10 = ${fmt(a)}`]);
dv(50,'Double it, then divide by 100.',()=>r(30,999),(n,a)=>[`Double ${n}: ${2*n}`,`÷ 100 = ${fmt(a)}`]);
dv(0.2,'Dividing by 0.2 is multiplying by 5.',()=>r(12,199),(n,a)=>[`÷ 0.2 is × 5`,`${n} × 10 = ${10*n}, half is ${a}`]);
dv(0.25,'Dividing by 0.25 is multiplying by 4: double twice.',()=>r(12,199),(n,a)=>[`÷ 0.25 is × 4`,`Double: ${2*n}`,`Double: ${a}`]);
dv(0.5,'Dividing by 0.5 is doubling.',()=>r(13,499),(n,a)=>[`÷ 0.5 is × 2`,`${n} × 2 = ${a}`]);
add(DIV,'short','Short division','Go digit by digit from the left, carrying each remainder into the next digit.',()=>{const d=r(3,9),q=r(102,999),n=d*q;let rem=0,qs='';const st:string[]=[];for(const ch of String(n)){const c=rem*10+ +ch,x=Math.floor(c/d);rem=c%d;if(!qs&&!x){continue}qs+=x;st.push(`${c} ÷ ${d} = ${x}${rem?`, carry ${rem}`:''}`)}st.push(`Read the digits: ${q}`);return{q:`${n} ÷ ${d}`,ans:q,steps:st}});

/* ---------- squares ---------- */
for(let A=1;A<=9;A++){const lo=10*A;
  const rule=A===4?'Count down from 50: 25 minus that gap gives the hundreds, the gap squared gives the last two digits.':A===5?'25 plus the units digit gives the hundreds; the units digit squared gives the last two digits.':A===9?'Find the gap below 100: the number minus the gap gives the hundreds, the gap squared gives the last two digits.':`Add the units digit to the number, multiply by ${lo}, then add the units digit squared.`;
  add(SQ,'sq'+lo,`Square numbers ${lo}–${lo+9}`,rule,()=>{const u=r(1,9),n=lo+u,ans=n*n;let st:string[];
    if(A===4){const d=50-n;st=[`${n} is ${d} below 50`,`25 − ${d} = ${25-d} hundreds`,`${d}² = ${p2(d*d)}`,`= ${ans}`]}
    else if(A===5)st=[`Units digit: ${u}`,`25 + ${u} = ${25+u} hundreds`,`${u}² = ${p2(u*u)}`,`= ${ans}`];
    else if(A===9){const d=100-n;st=[`${n} is ${d} below 100`,`${n} − ${d} = ${n-d} hundreds`,`${d}² = ${p2(d*d)}`,`= ${ans}`]}
    else st=[`${n} + ${u} = ${n+u}`,`${n+u} × ${lo} = ${(n+u)*lo}`,`${u}² = ${u*u}`,`${(n+u)*lo} + ${u*u} = ${ans}`];
    return{q:`${n}²`,ans,steps:st}})}
add(SQ,'sq100','Square numbers 100–109','The number plus its units digit gives the hundreds; the units digit squared gives the last two digits.',()=>{const u=r(1,9),n=100+u,ans=n*n;return{q:`${n}²`,ans,steps:[`${n} + ${u} = ${n+u} hundreds`,`${u}² = ${p2(u*u)}`,`Join: ${ans}`]}});
add(SQ,'sq5','Square numbers ending in 5','Multiply the tens by the next number up, then write 25 after it.',()=>{const t=r(1,19),n=10*t+5,ans=n*n;return{q:`${n}²`,ans,steps:[`Tens part: ${t}`,`${t} × ${t+1} = ${t*(t+1)}`,`Write 25 after it`,`= ${ans}`]}});
const sqAB=(id:string,name:string,rule:string,mk:()=>number[])=>add(SQ,id,name,rule,()=>{const[a,b,s]=mk(),n=a+s*b,ans=n*n,sg=s>0?'+':'−';return{q:`${n}²`,ans,steps:[`${n} = ${a} ${sg} ${b}`,`${a}² = ${a*a}`,`2 × ${a} × ${b} = ${2*a*b}`,`${b}² = ${b*b}`,`${a*a} ${sg} ${2*a*b} + ${b*b} = ${ans}`]}});
sqAB('sq05','Square numbers ending in 05','Treat it as (hundreds + 5)²: square the hundreds, add 2 × hundreds × 5, then add 25.',()=>[100*r(1,9),5,1]);
sqAB('sq15','Square numbers ending in 15','Treat it as (hundreds + 15)²: square the hundreds, add 2 × hundreds × 15, then add 225.',()=>[100*r(1,9),15,1]);
sqAB('sq25','Square numbers ending in 25','Treat it as (hundreds + 25)²: square the hundreds, add 50 × hundreds, then add 625.',()=>[100*r(1,9),25,1]);
sqAB('sq75','Square numbers ending in 75','Treat it as (next hundred − 25)²: square that hundred, subtract 50 × it, then add 625.',()=>[100*r(2,10),25,-1]);
sqAB('sq95','Square numbers ending in 95','Treat it as (next hundred − 5)²: square that hundred, subtract 10 × it, then add 25.',()=>[100*r(2,10),5,-1]);
sqAB('sq125','Square numbers ending in 125','Treat it as (thousands + 125)²: square the thousands, add 250 × thousands, then add 15625.',()=>[1000*r(1,9),125,1]);
add(SQ,'sq0','Square numbers ending in zeros','Square the part before the zeros, then write twice as many zeros.',()=>{const k=nz(2,25),z=pick([1,1,2]),n=k*10**z,ans=n*n;return{q:`${n}²`,ans,steps:[`${n} is ${k} with ${z} zero${z>1?'s':''}`,`${k}² = ${k*k}`,`Write ${2*z} zeros: ${ans}`]}});
add(SQ,'sq2','Square any 2-digit number','Round to the nearest 10, move the other way by the same amount, multiply those, then add the distance squared.',()=>{const n=nz(11,99),R=n%10>=5?n+10-n%10:n-n%10,d=Math.abs(R-n),m=2*n-R,ans=n*n;return{q:`${n}²`,ans,steps:[`Round ${n} ${R>n?'up':'down'} ${d} to ${R}`,`Move ${R>n?'down':'up'} ${d} instead: ${m}`,`${R} × ${m} = ${R*m}`,`Add ${d}² = ${d*d}: ${ans}`]}});

/* ---------- powers and roots ---------- */
const SQU:Record<number,number[]>={0:[0],1:[1,9],4:[2,8],5:[5],6:[4,6],9:[3,7]};
add(PR,'sqrt','Square root of a perfect square','Split off the last two digits. The biggest square that fits the front gives the tens digit; the last digit narrows the units to one or two choices.',()=>{const root=nz(11,99),n=root*root,front=Math.floor(n/100);let t=1;while((t+1)**2<=front)t++;const u=n%10,c=SQU[u],st=[`Split: ${front} | ${p2(n%100)}`,`Largest square in ${front}: ${t}² = ${t*t}, so the tens digit is ${t}`,`It ends in ${u}, so the units digit is ${c.join(' or ')}`];if(c.length>1){const m=10*t+5,big=n>m*m;st.push(`${m}² = ${m*m}; ${n} is ${big?'bigger':'smaller'}, so take ${big?c[1]:c[0]}`)}st.push(`√${n} = ${root}`);return{q:`√${n}`,ans:root,steps:st}});
const CU:Record<number,number>={0:0,1:1,2:8,3:7,4:4,5:5,6:6,7:3,8:2,9:9};
add(PR,'cbrt','Cube root of a perfect cube','Drop the last three digits: the biggest cube that fits the rest gives the tens. Each last digit belongs to exactly one units digit.',()=>{const root=nz(11,99),n=root**3,front=Math.floor(n/1000);let t=1;while((t+1)**3<=front)t++;const u=n%10;return{q:`∛${n}`,ans:root,steps:[`Drop the last three digits: ${front} | ${String(n%1000).padStart(3,'0')}`,`Largest cube in ${front}: ${t}³ = ${t**3}, so the tens digit is ${t}`,`It ends in ${u}, and only ${CU[u]}³ ends in ${u}: units digit ${CU[u]}`,`∛${n} = ${root}`]}});
add(PR,'root5','Fifth root of a 5th power','Drop the last five digits: the biggest 5th power that fits the rest gives the tens. A 5th power ends in the same digit as its root.',()=>{const root=nz(11,39),n=root**5,front=Math.floor(n/1e5);let t=1;while((t+1)**5<=front)t++;const u=n%10;return{q:`⁵√${n}`,ans:root,steps:[`Drop the last five digits: ${front} | ${String(n%1e5).padStart(5,'0')}`,`Largest 5th power in ${front}: ${t}⁵ = ${t**5}, so the tens digit is ${t}`,`It ends in ${u}, so the units digit is ${u}`,`= ${root}`]}});
add(PR,'cube','Cube a 2-digit number','A cube is the square times the number. Square first, then multiply by the tens and the units separately.',()=>{const n=nz(11,29),s=n*n,tn=Math.floor(n/10)*10,u=n%10,ans=n**3;return{q:`${n}³`,ans,steps:[`${n}² = ${s}`,`${s} × ${tn} = ${s*tn}`,`${s} × ${u} = ${s*u}`,`${s*tn} + ${s*u} = ${ans}`]}});
add(PR,'pow2','Powers of 2','Remember 2⁵ = 32, 2¹⁰ = 1024, 2¹⁵ = 32768 and 2²⁰ = 1048576, then double or halve from the nearest one.',()=>{const e=r(4,20),A=[5,10,15,20].reduce((b,x)=>Math.abs(x-e)<Math.abs(b-e)?x:b),st=[`Nearest anchor: 2${SUP(A)} = ${2**A}`];let v=2**A;for(let i=A;i<e;i++){v*=2;st.push(`× 2 = ${v}`)}for(let i=A;i>e;i--){v/=2;st.push(`÷ 2 = ${v}`)}st.push(`2${SUP(e)} = ${2**e}`);return{q:`2${SUP(e)}`,ans:2**e,steps:st}});

/* ---------- percentages ---------- */
const pc=(P:number,rule:string,mk:()=>number,steps:(n:number,a:number)=>string[])=>add(PC,'p'+String(P).replace('.','_'),`Find ${P}%`,rule,()=>{const n=mk(),ans=+(n*P/100).toFixed(6);return{q:`${P}% of ${n}`,ans,steps:steps(n,ans)}});
pc(0.5,'Find 1%, then halve it.',()=>100*r(2,99),(n,a)=>[`1% of ${n} = ${fmt(n/100)}`,`Half of that: ${fmt(a)}`]);
pc(1,'Move the decimal point two places left.',()=>r(120,9999),(n,a)=>[`${n} ÷ 100 = ${fmt(a)}`]);
pc(5,'Find 10%, then halve it.',()=>10*r(4,199),(n,a)=>[`10% of ${n} = ${n/10}`,`Half of that: ${fmt(a)}`]);
pc(10,'Move the decimal point one place left.',()=>r(120,9999),(n,a)=>[`${n} ÷ 10 = ${fmt(a)}`]);
pc(15,'Find 10%, then add half of it again.',()=>20*r(2,99),(n,a)=>[`10% of ${n} = ${n/10}`,`5% is half of that: ${n/20}`,`${n/10} + ${n/20} = ${fmt(a)}`]);
pc(20,'Find 10%, then double it.',()=>10*r(3,299),(n,a)=>[`10% of ${n} = ${n/10}`,`Double: ${fmt(a)}`]);
pc(25,'A quarter: halve, then halve again.',()=>4*r(5,250),(n,a)=>[`Half of ${n} = ${n/2}`,`Half again: ${fmt(a)}`]);
pc(40,'Find 10%, then multiply by 4.',()=>10*r(3,99),(n,a)=>[`10% of ${n} = ${n/10}`,`× 4 = ${fmt(a)}`]);
pc(50,'Just halve it.',()=>2*r(13,999),(n,a)=>[`Half of ${n} = ${fmt(a)}`]);
pc(75,'Half, plus half of that half.',()=>4*r(5,250),(n,a)=>[`50%: ${n/2}`,`25%: ${n/4}`,`${n/2} + ${n/4} = ${fmt(a)}`]);
pc(150,'The number plus half of it.',()=>2*r(10,500),(n,a)=>[`100%: ${n}`,`50%: ${n/2}`,`${n} + ${n/2} = ${fmt(a)}`]);
pc(200,'Double it.',()=>r(13,999),(n,a)=>[`${n} × 2 = ${fmt(a)}`]);
pc(250,'Double it, then add half of it.',()=>2*r(10,300),(n,a)=>[`200%: ${2*n}`,`50%: ${n/2}`,`${2*n} + ${n/2} = ${fmt(a)}`]);
pc(300,'Triple it.',()=>r(13,500),(n,a)=>[`${n} × 2 = ${2*n}`,`${2*n} + ${n} = ${fmt(a)}`]);
pc(500,'Times 5: half of times 10.',()=>r(13,500),(n,a)=>[`${n} × 10 = ${10*n}`,`Half: ${fmt(a)}`]);
pc(750,'Times 10, minus a quarter of that.',()=>4*r(3,100),(n,a)=>[`1000%: ${10*n}`,`A quarter of that: ${10*n/4}`,`${10*n} − ${10*n/4} = ${fmt(a)}`]);
add(PC,'phund','Percent of whole hundreds','x% of each hundred is x, so multiply x by the number of hundreds.',()=>{const x=r(2,99),h=r(2,9),n=100*h;return{q:`${x}% of ${n}`,ans:x*h,steps:[`${x}% of each hundred is ${x}`,`${n} has ${h} hundreds`,`${x} × ${h} = ${x*h}`]}});
add(PC,'pswap','Swap the percentage','x% of y equals y% of x. Pick whichever order is easier.',()=>{const y=pick([10,20,25,50]),F=({10:['one tenth',10],20:['one fifth',5],25:['a quarter',4],50:['half',2]} as Record<number,[string,number]>)[y];const x=y===25?4*r(3,24):y===50?2*r(6,49):y===20?5*r(3,19):r(12,99);const ans=x/F[1];return{q:`${x}% of ${y}`,ans,steps:[`Swap them: ${x}% of ${y} = ${y}% of ${x}`,`${y}% is ${F[0]}: ${x} ÷ ${F[1]} = ${fmt(ans)}`]}});

/* ---------- add and subtract ---------- */
add(AS,'addr','Add numbers near a hundred','Round the awkward number up to a hundred, add, then take back what you borrowed.',()=>{const R=100*r(2,9),k=r(1,4),a=R-k,b=r(103,899),ans=a+b;return{q:`${a} + ${b}`,ans,steps:[`${a} is ${R} − ${k}`,`${R} + ${b} = ${R+b}`,`Take back ${k}: ${ans}`]}});
add(AS,'subr','Subtract numbers near a hundred','Subtract the round number instead, then add back what you took away too much.',()=>{const a=r(300,999),R=100*r(2,Math.floor(a/100)),k=r(1,4),b=R-k,ans=a-b;return{q:`${a} − ${b}`,ans,steps:[`${b} is ${R} − ${k}`,`${a} − ${R} = ${a-R}`,`You took ${k} too many, add it back: ${ans}`]}});
add(AS,'addlr','Add left to right','Add the hundreds first, then the tens, then the units, keeping a running total.',()=>{const a=r(120,899),b=nz(111,899),h=Math.floor(b/100)*100,t=Math.floor(b%100/10)*10,u=b%10,ans=a+b;const st:string[]=[`${a} + ${h} = ${a+h}`];if(t)st.push(`+ ${t} = ${a+h+t}`);st.push(`+ ${u} = ${ans}`);return{q:`${a} + ${b}`,ans,steps:st}});
add(AS,'subup','Subtract by counting up','Count up from the smaller number to the next round hundred, then to the bigger number, and add the jumps.',()=>{const b=nz(121,689),a=r(Math.ceil(b/100)*100+12,999),R=Math.ceil(b/100)*100,ans=a-b;return{q:`${a} − ${b}`,ans,steps:[`${b} up to ${R}: +${R-b}`,`${R} up to ${a}: +${a-R}`,`${R-b} + ${a-R} = ${ans}`]}});
const fromP=(P:number)=>add(AS,'s'+P,`Subtract from ${P}`,'Take every digit from 9, except the last, which you take from 10.',()=>{const L=String(P).length-1;let n=r(10**(L-1)+1,P-1);if(n%10===0)n+=1;const d=String(n).padStart(L,'0').split('').map(Number),ans=P-n,names=['Units','Tens','Hundreds','Thousands'];return{q:`${P} − ${n}`,ans,steps:[...d.map((x,i)=>i<L-1?`${names[L-1-i]}: 9 − ${x} = ${9-x}`:`Units: 10 − ${x} = ${10-x}`),`= ${ans}`]}});
fromP(1000);fromP(10000);


export const CAT_GLYPH: Record<string, string> = { [MUL]: '×', [DIV]: '÷', [SQ]: 'x²', [PR]: '√', [PC]: '%', [AS]: '±' }
export const CAT_COLOR: Record<string, string> = {
  [MUL]: 'var(--cat-mul)', [DIV]: 'var(--cat-div)', [SQ]: 'var(--cat-sq)',
  [PR]: 'var(--cat-pr)', [PC]: 'var(--cat-pc)', [AS]: 'var(--cat-as)',
}
export const CATS = [...new Set(T.map(t => t.cat))]
export const tricksIn = (cat: string) => T.filter(t => t.cat === cat)
export const trickById = (id: string) => T.find(t => t.id === id) ?? T[0]
export const sameAnswer = (a: number, b: number) => Math.abs(a - b) < 1e-6

/* ---------- speed drill ---------- */
export const OPS = ['+', '−', '×', '÷'] as const
export const LV = ['Easy', 'Medium', 'Hard'] as const
export type Op = (typeof OPS)[number]
export type Level = (typeof LV)[number]
export const G: Record<Op, (l: Level) => [number, number, number]> = {
  '+': l => { const [a, b] = l === 'Easy' ? [r(2, 20), r(2, 20)] : l === 'Medium' ? [r(10, 99), r(10, 99)] : [r(100, 999), r(10, 999)]; return [a, b, a + b] },
  '−': l => { let [a, b] = l === 'Easy' ? [r(2, 20), r(2, 20)] : l === 'Medium' ? [r(10, 99), r(10, 99)] : [r(100, 999), r(10, 999)]; if (b > a) [a, b] = [b, a]; return [a, b, a - b] },
  '×': l => { const [a, b] = l === 'Easy' ? [r(2, 9), r(2, 9)] : l === 'Medium' ? [r(2, 12), r(11, 25)] : [r(11, 30), r(11, 30)]; return [a, b, a * b] },
  '÷': l => { const [b, q] = l === 'Easy' ? [r(2, 9), r(2, 9)] : l === 'Medium' ? [r(2, 12), r(3, 15)] : [r(6, 19), r(6, 25)]; return [b * q, b, q] },
}
export { r, pick }
