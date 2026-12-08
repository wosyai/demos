%%start
contact_std=namespace std "bootstrap.w";
native_graphics=extern wasm "native_webgl" {
 unit(i32,i32,f64,f64,f64,f64) execute;
 unit(i32,i32,i32,i32,i32,i32) attribute;
 f64(i32) query;
 unsafe unit(*?u8,i32,i32) define_uniform;
};
unit(i32,contact_std.utf8) contact_uniform=fn(slot,name){
 unsafe{native_graphics.define_uniform(name.data,core.int_trunc<i32>(name.length),slot);};
};
unit() contact_surface_setup=fn{
 contact_uniform(0,"surface");contact_uniform(1,"sheet");
 native_graphics.execute(9,0,0.0,0.0,0.0,0.0);
 native_graphics.execute(24,1,34962.0,0.0,0.0,0.0);
 native_graphics.attribute(0,4,5126,0,16,0);
 native_graphics.execute(9,4,0.0,0.0,0.0,0.0);
 native_graphics.execute(5,2,10.0,0.0,0.0,0.0);
 native_graphics.execute(26,0,10241.0,9729.0,0.0,0.0);
 native_graphics.execute(26,0,10240.0,9729.0,0.0,0.0);
 native_graphics.execute(26,0,10242.0,33071.0,0.0,0.0);
 native_graphics.execute(26,0,10243.0,33071.0,0.0,0.0);
};
unit() contact_surface_allocate=fn{
 native_graphics.execute(24,1,34962.0,0.0,0.0,0.0);
 native_graphics.execute(45,0,34962.0,core.sint_to_float<f64>(contact_atlas(4)),35048.0,0.0);
};
unit(i32) contact_surface_update=fn(kind){
 if(kind==0){
  native_graphics.execute(5,2,10.0,0.0,0.0,0.0);
  native_graphics.execute(48,3,6408.0,6408.0,5121.0,0.0);
 }else{
  native_graphics.execute(24,1,34962.0,0.0,0.0,0.0);
  native_graphics.execute(42,5,34962.0,0.0,0.0,0.0);
 };
};
unit(i32,f64,f64) contact_surface_draw=fn(count,w,h){
 if(count>0){
  f64 depth=native_graphics.query(6);f64 cull=native_graphics.query(1);
  f64 blend=native_graphics.query(7);f64 mask=native_graphics.query(0);
  f64 src=native_graphics.query(8);f64 dst=native_graphics.query(9);
  f64 src_alpha=native_graphics.query(10);f64 dst_alpha=native_graphics.query(11);
  native_graphics.execute(11,0,2929.0,0.0,0.0,0.0);
  native_graphics.execute(11,0,2884.0,0.0,0.0,0.0);
  native_graphics.execute(11,0,3042.0,1.0,0.0,0.0);
  native_graphics.execute(10,0,0.0,0.0,0.0,0.0);
  native_graphics.execute(12,0,770.0,771.0,0.0,0.0);
  native_graphics.execute(0,0,0.0,0.0,0.0,0.0);
  native_graphics.execute(5,2,10.0,0.0,0.0,0.0);
  native_graphics.execute(1,1,10.0,0.0,0.0,0.0);
  native_graphics.execute(39,0,w,h,0.0,0.0);
  native_graphics.execute(9,0,0.0,0.0,0.0,0.0);
  native_graphics.execute(13,0,4.0,0.0,core.sint_to_float<f64>(count),0.0);
  native_graphics.execute(9,4,0.0,0.0,0.0,0.0);
  native_graphics.execute(53,0,src,dst,src_alpha,dst_alpha);
  native_graphics.execute(10,0,mask,0.0,0.0,0.0);
  if(depth!=0.0){native_graphics.execute(11,0,2929.0,1.0,0.0,0.0);};
  if(cull!=0.0){native_graphics.execute(11,0,2884.0,1.0,0.0,0.0);};
  if(blend==0.0){native_graphics.execute(11,0,3042.0,0.0,0.0,0.0);};
 };
};
art = namespace orbital "visor/contact_art.w";
std = namespace std "bootstrap.w";
input = extern wasm "contact_scene" {
    f64(i32,i32) field;
    f64(f64) contact_sqrt;
};
engine = extern wasm "contact_engine" {
    f64(i32,i32) scan_value;
    i32() field_debris_count;
};
view = extern wasm "contact_view" {
    unsafe unit(i32,i32,*?u8,u32) copy;
    unit(i32,f64) number;
    unsafe unit(i32,i32,*?u8,u32) theme;
};
f64(f64) abs=fn(x){if(x<0.0){-x}else{x}};
f64(f64,f64) min=fn(x,y){if(x<y){x}else{y}};
f64(f64,f64) max=fn(x,y){if(x>y){x}else{y}};
f64(f64,f64,f64) clamp=fn(x,a,b){max(a,min(b,x))};
bool(f64) finite=fn(x){x-x==0.0};
f64(f64,f64) hypot=fn(x,y){
    f64 ax=abs(x);f64 ay=abs(y);f64 big=max(ax,ay);
    if(big==0.0){0.0}else{
        f64 r=min(ax,ay)/big;input.contact_sqrt(1.0+r*r)*big
    }
};
f64(f64) round_up=fn(x){
    if(x>=4503599627370496.0){x}else{
        f64 f=core.sint_to_float<f64>(core.float_to_sint_trunc<i64>(x));
        if(x-f>=0.5){f+1.0}else{f}
    }
};
f64(f64) tenths=fn(n){
    f64 v=n*10.0;
    f64 f=core.sint_to_float<f64>(core.float_to_sint_trunc<i64>(v));
    f64 frac=v-f;
    if(frac==0.5){
        f64 high=(n+134217728.0)-134217728.0;
        f64 low=n-high;
        if(low*10.0-(v-high*10.0)>=0.0){f+1.0}else{f}
    }else{if(frac>0.5){f+1.0}else{f}}
};
struct copy Row {i32 seq;f64 weight;f64 norm;f64 id;f64 x;f64 y;f64 d;f64 slot;f64 peer;f64 group;bool hide;}
Row nil={.seq=-1;.weight=0.0;.norm=0.0;.id=0.0;.x=0.0;.y=0.0;.d=0.0;.slot=0.0;.peer=0.0;.group=0.0;.hide=false;};
i32 relay_count=0;
f64(i32,i32) relay_field=fn(row,lane){
    f64 value=input.field(row,lane);
    if(lane>=6&&value!=value){0.0}else{value}
};
f64(i32) weight=fn(i){
    if(i<relay_count){relay_field(i,4)}else{
        if(engine.scan_value(i-relay_count+1,4)==2.0){2.0}else{0.0}
    }
};
f64(i32,i32) source=fn(i,lane){
    if(i<relay_count){relay_field(i,lane)}else{
        i32 slot=i-relay_count+1;
        if(lane==5){core.sint_to_float<f64>(slot)}else{
        if(lane==8){1.0}else{
            engine.scan_value(slot,if(lane>=6){lane+6}else{lane})
        }}
    }
};
Row(i32) read=fn(i){
    f64 w=weight(i);
    if(w>=1.0){
        f64 x=source(i,1);f64 y=source(i,2);f64 d=source(i,3);
        if(finite(x+y+d)&&d>=0.0&&abs(x)<=1.0&&abs(y)<=1.0){
            {.seq=i;.weight=w;.norm=hypot(x,y);.id=source(i,0);.x=x;.y=y;.d=d;.slot=source(i,5);.peer=source(i,6);.group=source(i,7);.hide=source(i,8)!=0.0;}
        }else{nil}
    }else{nil}
};
bool(Row,Row) before=fn(p,q){
    p.weight>q.weight||(p.weight==q.weight&&(p.norm<q.norm||(p.norm==q.norm&&p.seq<q.seq)))
};
Row[7] ranked=[nil,nil,nil,nil,nil,nil,nil];
unit(i32,Row) insert=fn(i,r){
    if(i<7&&r.seq>=0){
        u64 idx=core.int_extend<u64>(i);
        Row prior=ranked[idx];
        if(prior.seq<0||before(r,prior)){
            ranked[idx]=r;
            insert(i+1,prior);
        }else{insert(i+1,r);};
    };
};
unit(i32,i32) scan=fn(i,count){
    if(i<count){insert(0,read(i));scan(i+1,count);};
};
unit(i32) reset_ranks=fn(i){
    if(i<7){ranked[core.int_extend<u64>(i)]=nil;reset_ranks(i+1);};
};
bool(i32,i32,f64) member=fn(i,n,peer){
    if(i<n){if(source(i,5)==peer&&weight(i)>0.0){true}else{member(i+1,n,peer)}}else{false}
};
struct copy Item {f64 id;f64 slot;f64 x;f64 y;f64 bx;f64 by;f64 bw;bool focus;bool label;bool hide;i32 group;i32 unit_kind;f64 amount;}
Item none={.id=0.0;.slot=0.0;.x=0.0;.y=0.0;.bx=0.0;.by=0.0;.bw=0.0;.focus=false;.label=false;.hide=false;.group=0;.unit_kind=0;.amount=0.0;};
Item[7] chosen=[none,none,none,none,none,none,none];
Item[7] previous_items=[none,none,none,none,none,none,none];
i32 previous_count=-1;f64 previous_width=0.0;f64 previous_height=0.0;
i32 texture_count=-1;
Item[7] texture_items=[none,none,none,none,none,none,none];
bool(f64,f64,f64,Item) clash=fn(x,y,w,p){
    p.label&&p.bx<x+w&&p.bx+p.bw>x&&p.by<y+34.0&&p.by+34.0>y
};
bool(Item,Item) same_art=fn(a,b){
    a.id==b.id&&a.slot==b.slot&&a.focus==b.focus&&a.label==b.label&&a.group==b.group&&a.unit_kind==b.unit_kind&&a.amount==b.amount
};
bool(Item,Item) same_pose=fn(a,b){
    same_art(a,b)&&a.x==b.x&&a.y==b.y&&a.bx==b.bx&&a.by==b.by&&a.bw==b.bw&&a.hide==b.hide
};
i32(f64) group_code=fn(g){
    if(g==1.0){1}else{if(g==2.0){2}else{if(g==3.0){3}else{if(g==4.0){4}else{5}}}}
};
unit(i32,i32,std.utf8) text=fn(slot,part,s){
    unsafe{view.copy(slot,part,s.data,core.int_trunc<u32>(s.length));};
};
unit(i32,Item) write_title=fn(i,p){
    f64 k=p.id;
    if(k==1.0){text(i,0,"KESTREL");}else{if(k==2.0){text(i,0,"COOLING DATACENTER");}else{
    if(k==3.0){text(i,0,"RELAY DATACENTER");}else{if(k==4.0){text(i,0,"POWER DATACENTER");}else{
    if(k==10.0){text(i,0,"APPLE");}else{if(k==11.0){text(i,0,"COOLANT CARTRIDGE");}else{
    if(k==12.0){text(i,0,"REPLACEMENT DISH");}else{if(k==13.0||k==103.0){text(i,0,"KEYBOARD");}else{
    if(k==101.0){text(i,0,"REFRIGERATOR");}else{if(k==102.0){text(i,0,"TOASTER");}else{
    if(k==104.0){text(i,0,"DESK CHAIR");}else{if(k==105.0){text(i,0,"SATELLITE DISH");}else{
    if(k==106.0){text(i,0,"GENERATOR");}else{if(k==107.0){text(i,0,"TEDDY BEAR");}else{text(i,0,"DRIFTING OBJECT");};};};};};};};};};};};};};};
};
unit(i32,Item) write_detail=fn(i,p){
    if(p.group==1){text(i,1,"KESTREL DRIFT · ");};if(p.group==2){text(i,1,"COOLING DRIFT · ");};
    if(p.group==3){text(i,1,"RELAY DRIFT · ");};if(p.group==4){text(i,1,"POWER DRIFT · ");};
    if(p.group==5){text(i,1,"DRIFT GROUP · ");};
    if(p.unit_kind==1){
        i32 ticks=core.float_to_sint_trunc<i32>(p.amount);
        view.number(i,core.sint_to_float<f64>(ticks/10));text(i,1,".");view.number(i,core.sint_to_float<f64>(ticks%10));
    }else{view.number(i,p.amount);};
    if(p.unit_kind==0){text(i,1," m");}else{text(i,1," km");};
};
bool(i32,i32,f64,f64,f64) fits=fn(j,i,bx,by,w){
    if(j<i){if(clash(bx,by,w,chosen[core.int_extend<u64>(j)])){false}else{fits(j+1,i,bx,by,w)}}else{true}
};
Item(i32,i32,Row,f64,f64) layout=fn(i,n,r,width,height){
    f64 x=width*(0.5+0.5*r.x);f64 y=height*(0.5-0.5*r.y);
    f64 w=min(width-26.0,if(width<450.0){146.0}else{181.0});
    f64 bx=clamp(x+11.0,9.0,width-w-9.0);f64 by=clamp(y-18.0,10.0,height-44.0);
    bool focus=r.weight>=2.0;
    bool label=focus&&fits(0,i,bx,by,w);
    i32 g=if(label&&r.peer>0.0&&member(0,n,r.peer)){group_code(r.group)}else{0};
    i32 k=if(!label||r.d<1000.0){0}else{if(r.d<10000.0){1}else{2}};
    f64 d=if(label){if(k==0){round_up(r.d)}else{if(k==1){tenths(r.d/1000.0)}else{round_up(r.d/1000.0)}}}else{0.0};
    {.id=r.id;.slot=r.slot;.x=x;.y=y;.bx=bx;.by=by;.bw=w;.focus=focus;.label=label;.hide=r.hide;.group=g;.unit_kind=k;.amount=d;}
};
i32(i32,i32,f64,f64) choose=fn(i,n,width,height){
    if(i<7){
        Row next=ranked[core.int_extend<u64>(i)];
        if(next.seq<0){i}else{
            chosen[core.int_extend<u64>(i)]=layout(i,n,next,width,height);
            choose(i+1,n,width,height)
        }
    }else{i}
};
bool dirty=false;
bool texture=false;
unit(i32,i32) compare=fn(i,count){
    if(i<count){
        u64 idx=core.int_extend<u64>(i);
        Item p=chosen[idx];Item old=previous_items[idx];Item old_text=texture_items[idx];
        if(!same_pose(p,old)){dirty=true;};
        if(!same_art(p,old_text)){texture=true;};
        previous_items[idx]=p;
        compare(i+1,count);
    };
};
unit(i32,Item) emit_item=fn(i,p){
    if(!p.hide){
        f64 size=if(p.focus){24.0}else{18.0};
        f64 u=if(p.focus){25.0}else{0.0};
        art.quad(p.x-size*0.5,p.y-size*0.5,size,size,u,0.0,24.0,24.0);
    };
    if(p.label){art.quad(p.bx,p.by,p.bw,34.0,0.0,29.0+core.sint_to_float<f64>(i)*55.0,256.0,54.0);};
};
unit(i32,i32) send=fn(i,count){
    if(i<count){
        u64 idx=core.int_extend<u64>(i);
        Item p=chosen[idx];
        if(dirty){emit_item(i,p);};
        if(texture){
            if(p.label){write_title(i,p);write_detail(i,p);};
            texture_items[idx]=p;
        };
        send(i+1,count);
    };
};
cargo = extern wasm "contact_cargo" {f64(i32) cargo_render_value;};
i32(i32,i32,f64,f64) contact_layout_observed=fn(relays,scan_visible,width,height){
 contact_layout(relays,scan_visible,if(cargo.cargo_render_value(11)!=0.0){1}else{0},width,height)
};
i32(i32,i32,i32,f64,f64) contact_layout=fn(relays,scan_visible,cargo_visible,width,height){
    relay_count=relays;
    i32 n=if(scan_visible!=0&&cargo_visible!=0){relays+7+engine.field_debris_count()}else{relays};
    bool valid=width>=26.0&&height>=44.0&&finite(width+height);
    i32 count=if(valid){reset_ranks(0);scan(0,n);choose(0,n,width,height)}else{0};
    f64 memo_width=if(valid){width}else{0.0};f64 memo_height=if(valid){height}else{0.0};
    dirty=count!=previous_count||memo_width!=previous_width||memo_height!=previous_height;
    texture=count!=texture_count;
    compare(0,count);
    previous_width=memo_width;previous_height=memo_height;previous_count=count;
    if(dirty||texture){art.reset_geometry();};
    if(count==0){
        if(dirty){art.finish_geometry(width,height);1}else{0}
    }else{
        if(texture){texture_count=count;};
        if(dirty||texture){send(0,count);};
        if(dirty||texture){art.finish_geometry(width,height);};
        if(texture){3}else{if(dirty){1}else{0}}
    }
};
unit(i32,i32,std.utf8) ink_token=fn(slot,property,value){
 unsafe{view.theme(slot,property,value.data,core.int_trunc<u32>(value.length));};
};
i32(i32) contact_atlas=fn(lane){art.atlas(lane)};
unit() contact_theme=fn{
 ink_token(0,0,"rgba(142,255,222,.72)");ink_token(1,1,"#d8fff2");ink_token(2,1,"#7acbbd");
 ink_token(3,2,"#a0ffe1");ink_token(4,2,"rgba(2,32,40,.86)");ink_token(5,1,"rgba(133,246,220,.74)");
 ink_token(6,2,"#d6fff7");ink_token(7,2,"#9de3dd");
 ink_token(0,-1,"730 17px system-ui, sans-serif");ink_token(1,-1,"620 14px ui-monospace, monospace");
};
unit(i32,i32) paint_contacts=fn(slot,n){
    if(slot<n){
        if(texture_items[core.int_extend<u64>(slot)].label){art.contact_ink(slot,1);};
        paint_contacts(slot+1,n);
    };
};
unit() contact_ink=fn{
    art.contact_ink(-1,0);
    paint_contacts(0,texture_count);
};
%%end
