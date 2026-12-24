#!/bin/bash
# Status line: model name + context-window usage progress bar.
input=$(cat)
parsed=$(printf '%s' "$input" | node -e '
let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{
let j={};try{j=JSON.parse(s)}catch(e){}
const g=(v)=>(v===undefined||v===null)?"":String(v);
const model=g(j.model&&j.model.display_name);
const used=g(j.context_window&&j.context_window.used_percentage);
process.stdout.write([model,used].join("\n"));
});' 2>/dev/null)
{ IFS= read -r model; IFS= read -r used; } <<< "$parsed"
[ -n "$model" ] && printf '\033[36m[%s]\033[00m' "$model"
if [ -n "$used" ]; then
  pct=$(printf '%.0f' "$used")
  [ "$pct" -gt 100 ] && pct=100
  [ "$pct" -lt 0 ] && pct=0
  width=10
  filled=$((pct * width / 100))
  bar=""
  for ((i=0; i<width; i++)); do
    if [ "$i" -lt "$filled" ]; then bar="${bar}█"; else bar="${bar}░"; fi
  done
  if [ "$pct" -ge 80 ]; then color='\033[31m'; elif [ "$pct" -ge 50 ]; then color='\033[33m'; else color='\033[32m'; fi
  printf " Context ${color}%s %s%%\033[00m" "$bar" "$pct"
fi
