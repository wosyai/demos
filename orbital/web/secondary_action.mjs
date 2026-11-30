// The displayed receipt is passed back unchanged; Wosy rejects stale actions.
export function createSecondaryAction({engine,available,refresh=()=>{}}){
 const query=()=>available()?engine()?.secondary_action?.(0)??0:0;
 const execute=(displayed=0)=>{
  if(!available())return 0;
  const api=engine();
  const command=displayed||api?.secondary_action?.(0);
  if(!command)return 0;
  const result=api?.secondary_action?.(command)??0;
  if(result)refresh();
  return result;
 };
 return {query,execute};
}
