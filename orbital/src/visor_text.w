%%start
std=namespace std "bootstrap.w";
ucd=namespace orbital "unicode_lower_17.w";
canvas=extern wasm "visor_text_canvas" {
    unsafe unit(*?u8,u32) fill_source;
    unsafe f64(*?u8,u32) width;
    unsafe unit(*?u8,u32) line;
};
struct VisorBytes { u8[] bytes; i64 start; }
u64(i64,i64) at_index=fn(start,offset){
    i64 absolute=start+offset;
    core.bitcast<u64>(absolute)
};
u8(*VisorBytes,i64) byte=fn(p,i){(*p).bytes[at_index((*p).start,i)]};
unit(*!VisorBytes,i64,u8) set=fn(p,i,b){(*p).bytes[at_index((*p).start,i)]=b;};
i64(u8) scalar_len=fn(b){if(b<128){1}else{if(b<224){2}else{if(b<240){3}else{4}}}};
i64(*VisorBytes,i64,i64,i64) scalar_tail=fn(p,i,end,code){
    if(i<end){i64 part=core.int_extend<i64>(byte(p,i));scalar_tail(p,i+1,end,code*64+part-128)}else{code}
};
i64(*VisorBytes,i64,i64) scalar=fn(p,i,c){
    i64 b=core.int_extend<i64>(byte(p,i));
    i64 prefix=if(c==2){192}else{if(c==3){224}else{240}};
    if(c==1){b}else{scalar_tail(p,i+1,i+c,b-prefix)}
};
bool(i64) space=fn(c){
    (c>=9&&c<=13)||c==32||c==160||c==5760||(c>=8192&&c<=8202)||c==8232||c==8233||c==8239||c==8287||c==12288||c==65279
};
unit(*!VisorBytes,i64,*VisorBytes,i64,i64) copy=fn(dst,at,src,offset,n){
    if(n>0){set(&!(*dst),at,byte(src,offset));copy(&!(*dst),at+1,src,offset+1,n-1);};
};
unit(*!VisorBytes,i64,i64,i64) copy_within=fn(p,at,offset,n){
    if(n>0){u8 b=byte(&(*p),offset);set(&!(*p),at,b);copy_within(&!(*p),at+1,offset+1,n-1);};
};
i64(*!VisorBytes,i64,i64,i64,bool) normalize=fn(p,at,n,written,pending){
    if(at>=n){written}else{
        i64 c=scalar_len(byte(&(*p),at));
        if(space(scalar(&(*p),at,c))){normalize(&!(*p),at+c,n,written,written>0)}else{
            i64 dst=if(pending){written+1}else{written};
            if(pending){set(&!(*p),written,32);};
            copy_within(&!(*p),dst,at,c);
            normalize(&!(*p),at+c,n,dst+c,false)
        }
    }
};
f64(*VisorBytes,i64) measure=fn(p,n){
    unsafe{canvas.width(&?(*p).bytes[core.bitcast<u64>((*p).start)],core.int_trunc<u32>(n))}
};
unit(*VisorBytes,i64) emit=fn(p,n){
    if(n>0){
        if(laid_out){emit_at(p,n);}else{unsafe{canvas.line(&?(*p).bytes[core.bitcast<u64>((*p).start)],core.int_trunc<u32>(n));};};
    };
};
i64(*VisorBytes,i64,i64) token_end=fn(p,i,n){if(i>=n){i}else{if(byte(p,i)==32){i}else{token_end(p,i+1,n)}}};
i64(*VisorBytes,i64) previous_scalar=fn(p,i){
    if(i<=0){0}else{
        u8 b=byte(p,i-1);
        if(b>=128&&b<192){previous_scalar(p,i-1)}else{i-1}
    }
};
bool(*VisorBytes,i64) has_suffix=fn(p,n){
    n>=3&&byte(p,n-3)==226&&byte(p,n-2)==128&&byte(p,n-1)==166
};
i64(*!VisorBytes,i64,f64) ellipsize=fn(p,n,max){
    set(&!(*p),n,226);set(&!(*p),n+1,128);set(&!(*p),n+2,166);
    if(measure(&(*p),n+3)<=max){n+3}else{
        if(n>0){
            i64 previous=previous_scalar(&(*p),n);
            ellipsize(&!(*p),previous,max)
        }else{0}
    }
};
unit(*VisorBytes,i64,*!VisorBytes,i64,i64,i32,i32,f64) wrap=fn(source,n,draft,pos,written,index,limit,max){
    if(pos>=n){emit(&(*draft),written);}else{
        i64 end=token_end(source,pos,n);
        i64 offset=if(written>0){written+1}else{0};
        if(written>0){set(&!(*draft),written,32);};
        copy(&!(*draft),offset,source,pos,end-pos);
        i64 joined=offset+end-pos;
        if(measure(&(*draft),joined)<=max){
            wrap(source,n,&!(*draft),end+1,joined,index,limit,max);
        }else{
            if(written>0&&index+1>=limit){
                i64 final=if(has_suffix(&(*draft),written)){written}else{ellipsize(&!(*draft),written,max)};
                emit(&(*draft),final);
            }else{
                if(written>0){emit(&(*draft),written);};
                i32 next=if(written>0){index+1}else{index};
                copy(&!(*draft),0,source,pos,end-pos);
                i64 count=if(measure(&(*draft),end-pos)<=max){end-pos}else{ellipsize(&!(*draft),end-pos,max)};
                wrap(source,n,&!(*draft),end+1,count,next,limit,max);
            };
        };
    };
};
i32(i32,f64,f64,i32) lines_for=fn(role,height,start,prompt){
    if(role==1){if(height>=95.0){2}else{1}}else{
        f64 threshold=if(prompt!=0){30.0}else{15.0};
        if(role==2&&height-7.0-start>=threshold){2}else{1}
    }
};
unit(u32,f64,i32,f64,f64,i32) visor_text=fn(length,max,role,height,start,prompt){
    if(length>0){
        i64 n=core.int_extend<i64>(length);u64 size=core.int_extend<u64>(length);
        u8[size] storage;
        VisorBytes bytes={.bytes=storage;.start=0;};
        unsafe{canvas.fill_source(&?bytes.bytes[0],length);};
        if(role==0&&measure(&bytes,n)<=max){emit(&bytes,n);}
        else{
            i64 clean=normalize(&!bytes,0,n,0,false);
            if(clean>0){
                u64 extent=size+8;
                u8[extent] output;
                VisorBytes draft={.bytes=output;.start=0;};
                wrap(&bytes,clean,&!draft,0,0,0,lines_for(role,height,start,prompt),max);
            };
        };
    };
};
panel=extern wasm "visor_panel_canvas" {
    i64(i32,i32) size;
    unsafe unit(i32,i32,*?u8,u32) field;
    f64(i32,i32,f64,f64,f64,f64) art;
    unsafe unit(f64,f64,f64,f64,i32,i32,*?u8,u32) font;
    unit(i32,f64,f64,f64,f64) primitive;
    unit(i32,i32,i32) tint;
    unit(f64,f64,f64,f64,i32,i32,i32,i32,f64,f64) bar;
    unsafe unit(*?u8,u32) scrim_color;

};
unit(i32,f64,f64,i32,i32) path_stroke=fn(path,w,h,palette,accent){
    panel.primitive(2,core.sint_to_float<f64>(path),w,h,0.0);
    panel.tint(1,palette,accent);
    panel.primitive(3,0.0,0.0,0.0,0.0);
};
unit(i32,f64,f64,i32,i32) styled_edge=fn(path,w,h,palette,accent){
    panel.primitive(0,0.0,0.0,0.0,0.0);
    panel.primitive(4,0.78,0.0,0.0,0.0);
    panel.tint(2,palette,accent);
    panel.primitive(5,2.6,0.0,0.0,0.0);
    path_stroke(path,w,h,palette,accent);
    panel.primitive(1,0.0,0.0,0.0,0.0);
};
unit(f64,f64,f64,i32,i32) styled_dot=fn(x,y,r,palette,accent){
    panel.primitive(0,0.0,0.0,0.0,0.0);
    panel.tint(0,palette,accent);
    panel.tint(2,palette,accent);
    panel.primitive(5,4.0,0.0,0.0,0.0);
    panel.primitive(9,0.0,0.0,0.0,0.0);
    panel.primitive(6,x,y,r,6.283185307179586);
    panel.primitive(8,0.0,0.0,0.0,0.0);
    panel.primitive(1,0.0,0.0,0.0,0.0);
};
unit(f64,f64,f64,f64,i32) styled_bar=fn(x,y,w,ratio,burn){
    panel.primitive(0,0.0,0.0,0.0,0.0);
    panel.tint(2,5,burn);
    panel.bar(x,y,w,ratio,10,0,5,burn,3.0,0.0);
    panel.primitive(1,0.0,0.0,0.0,0.0);
};
std.utf8 panel_sans_family="system-ui, sans-serif";
std.utf8 panel_mono_family="ui-monospace, Consolas, monospace";
unit(f64,f64,f64,f64,i32,i32,bool) set_panel_font=fn(x,y,size,weight,tone,accent,mono){
    std.utf8 family=if(mono){panel_mono_family}else{panel_sans_family};
    unsafe{panel.font(x,y,size,weight,tone,accent,family.data,core.int_trunc<u32>(family.length));};
};
u64(i64) memory_size=fn(n){core.int_extend<u64>(core.int_trunc<u32>(n))};
i64(*VisorBytes,i64,i64) trim_start=fn(p,n,i){
    if(i>=n){i}else{
        i64 c=scalar_len(byte(p,i));
        if(space(scalar(p,i,c))){trim_start(p,n,i+c)}else{i}
    }
};
i64(*VisorBytes,i64,i64,i64) trim_end=fn(p,n,i,last){
    if(i>=n){last}else{
        i64 c=scalar_len(byte(p,i));
        trim_end(p,n,i+c,if(space(scalar(p,i,c))){last}else{i+c})
    }
};
i32(i32) field_source=fn(id){if(id>=20){1}else{0}};
i32(i32) field_address=fn(id){if(field_source(id)!=0){id-20}else{id}};
i64(i32) field_size=fn(id){panel.size(field_source(id),field_address(id))};
unit(i32,*!VisorBytes,i64,u32) wire_field=fn(id,p,offset,n){
    unsafe{panel.field(field_source(id),field_address(id),&?(*p).bytes[at_index((*p).start,offset)],n);};
};
i64(i32) field_length=fn(id){i64 n=field_size(id);if(n<0){0}else{n}};
VisorBytes(i32,i64) field=fn(id,n){
    u64 extent=memory_size(n)+1;
    u8[extent] storage;
    VisorBytes content={.bytes=storage;.start=0;};
    if(n>0){wire_field(id,&!content,0,core.int_trunc<u32>(n));};
    content
};
i64(i32[6],u64,u64) parts_length=fn(parts,count,i){
    if(i>=count){0}else{field_length(parts[i])+parts_length(parts,count,i+1)}
};
unit(i32[6],u64,u64,*!VisorBytes,i64) parts_copy=fn(parts,count,i,dst,at){
    if(i<count){
        i32 id=parts[i];i64 n=field_length(id);
        if(n>0){wire_field(id,&!(*dst),at,core.int_trunc<u32>(n));};
        parts_copy(parts,count,i+1,&!(*dst),at+n);
    };
};
bool(i32) present=fn(i){field_size(i)>=0};
bool(i32) nonempty=fn(i){field_size(i)>0};
f64(i32,i32) token=fn(group,lane){panel.art(0,group,core.sint_to_float<f64>(lane),0.0,0.0,0.0)};
f64(i32,f64) span=fn(lane,w){panel.art(1,lane,w,0.0,0.0,0.0)};
f64(i32,bool,f64) layout=fn(group,flag,w){panel.art(2,group,if(flag){1.0}else{0.0},w,0.0,0.0)};
f64(i32,i32,f64,f64,f64,bool) type_value=fn(lane,kind,w,n,i,low){
    panel.art(3+lane,kind,w,n,i,if(low){1.0}else{0.0})
};
unit(*!VisorBytes,i64,f64,f64,f64,f64,f64,i32,i32,bool) paint=fn(text,length,x,y,size,weight,max,ink,accent,mono){
    if(length>0){
        set_panel_font(x,y,size,weight,ink,accent,mono);
        if(measure(&(*text),length)<=max){emit(&(*text),length);}
        else{
            i64 clean=normalize(&!(*text),0,length,0,false);
            if(clean>0){
                u64 extent=memory_size(length)+8;
                u8[extent] output;
                VisorBytes draft={.bytes=output;.start=0;};
                wrap(&(*text),clean,&!draft,0,0,0,1,max);
            };
        };
    };
};
unit(i32,f64,f64,f64,f64,f64,i32,i32,bool) paint_field=fn(id,x,y,size,weight,max,ink,accent,mono){
    i64 n=field_length(id);VisorBytes content=field(id,n);
    paint(&!content,n,x,y,size,weight,max,ink,accent,mono);
};
unit(i32[6],u64,f64,f64,f64,f64,f64,i32,i32,bool) paint_parts=fn(parts,count,x,y,size,weight,max,ink,accent,mono){
    i64 n=parts_length(parts,count,0);
    u64 extent=memory_size(n)+1;
    u8[extent] storage;
    VisorBytes content={.bytes=storage;.start=0;};
    parts_copy(parts,count,0,&!content,0);
    paint(&!content,n,x,y,size,weight,max,ink,accent,mono);
};
unit(i32,f64,f64,bool,f64,i32) metric=fn(id,x,w,low,ratio,burn){
    f64 y=type_value(1,2,0.0,1.0,0.0,low);
    f64 size=type_value(2,2,0.0,1.0,0.0,low);
    paint_field(20+id+4,x,token(5,1),token(5,2),token(5,3),w,1,0,true);
    paint_field(8+id,x,y,size,token(6,3),w,0,0,true);
    if(id==2&&ratio>=0.0){
        styled_bar(x,type_value(4,2,0.0,1.0,0.0,low),layout(5,false,w),ratio,burn);
    };
};
f64(i32) rate=fn(id){if(present(8+id)){1.0}else{0.0}};
unit(i32,f64,f64,bool,f64,i32) metrics=fn(id,index,w,low,ratio,burn){
    if(id<=4){
        f64 speed=rate(1);f64 fuel=rate(2);f64 oxygen=rate(3);f64 altitude=rate(4);
        f64 n=speed+fuel+oxygen+altitude;
        if(present(8+id)){
            metric(id,type_value(0,2,w,n,index,low),type_value(3,2,w,n,index,low),low,ratio,burn);
            metrics(id+1,index+1.0,w,low,ratio,burn);
        }else{metrics(id+1,index,w,low,ratio,burn);};
    };
};
unit(i32,std.utf8,f64,f64) scrim=fn(profile,color,w,h){
    unsafe{panel.scrim_color(color.data,core.int_trunc<u32>(color.length));};
    panel.primitive(2,core.sint_to_float<f64>(profile),w,h,0.0);
    panel.primitive(7,0.0,0.0,0.0,0.0);
    panel.primitive(8,0.0,0.0,0.0,0.0);
};
unit(f64,f64,bool,bool,f64) status_panel=fn(w,h,low,thrust,ratio){
    i32 burn=if(thrust){1}else{0};
    scrim(0,"rgba(3,18,27,0.86)",w,h);
    styled_edge(3,w,h,5,burn);
    styled_dot(token(2,0)+2.0,token(4,1)-3.0,1.6,6,burn);
    i32 state=if(nonempty(7)){7}else{if(thrust){22}else{8}};
    if(present(10)&&present(13)){
        i32[6] header=[state,29,9,31,25,0];
        paint_parts(header,if(present(9)){5}else{1},token(4,0),layout(0,low,w),token(1,2),token(1,3),span(2,w),1,0,true);
        i32[6] fuel=[23,10,30,13,31,25];
        paint_parts(fuel,6,token(2,0),layout(1,low,w),token(2,2),token(2,3),span(3,w),0,0,false);
        if(present(11)){
            i32[6] oxygen=[24,11,0,0,0,0];
            paint_parts(oxygen,2,token(3,0),layout(2,low,w),token(3,2),token(3,3),span(4,w),0,0,false);
        };
        if(ratio>=0.0){
            styled_bar(type_value(0,3,w,0.0,0.0,low),type_value(1,3,w,0.0,0.0,low),type_value(2,3,w,0.0,0.0,low),ratio,burn);
        };
    }else{
        paint_field(state,token(4,0),token(4,1),token(4,2),token(4,3),span(2,w),1,0,true);
        metrics(1,0.0,w,low,ratio,burn);
        if(nonempty(14)){paint_field(14,token(7,0),token(7,1),token(7,2),token(7,3),span(5,w),0,0,false);};
    };
};
bool laid_out=false;
i32 block_role=0;
f64 block_width=0.0;
bool block_low=false;
f64 block_titles=0.0;
f64 block_line=0.0;
i32 block_tone=0;
i32 block_accent=0;
unit(*VisorBytes,i64) emit_at=fn(data,n){
    i32 r=block_role;
    set_panel_font(type_value(0,r,block_width,block_titles,block_line,block_low),type_value(1,r,block_width,block_titles,block_line,block_low),
        type_value(2,r,block_width,block_titles,block_line,block_low),type_value(4,r,block_width,block_titles,block_line,block_low),block_tone,block_accent,false);
    unsafe{canvas.line(&?(*data).bytes[core.bitcast<u64>((*data).start)],core.int_trunc<u32>(n));};
    block_line=block_line+1.0;
};
f64(*VisorBytes,i64,i32,f64,f64,bool,f64,i32,i32,i32,f64,bool) paint_block=fn(text,size,role,w,h,low,titles,tone,accent,font_group,start,has_prompt){
    block_role=role-1;block_width=w;block_low=low;block_titles=titles;
    block_line=0.0;block_tone=tone;block_accent=accent;
    if(size>0){
        u64 capacity=memory_size(size);
        u8[capacity] input;
        VisorBytes src={.bytes=input;.start=0;};
        copy(&!src,0,text,0,size);
        i64 clean=normalize(&!src,0,size,0,false);
        if(clean>0){
            f64 weight=if(font_group<0){type_value(4,0,w,0.0,0.0,low)}else{token(font_group,3)};
            f64 font_size=if(font_group<0){type_value(2,0,w,0.0,0.0,low)}else{token(font_group,2)};
            set_panel_font(0.0,0.0,font_size,weight,tone,accent,false);
            u64 extent=capacity+8;
            u8[extent] output;
            VisorBytes draft={.bytes=output;.start=0;};
            laid_out=true;
            wrap(&src,clean,&!draft,0,0,0,lines_for(role,h,start,if(has_prompt){1}else{0}),span(1,w));
            laid_out=false;
        };
    };
    block_line
};
i32() contact_mode=fn{
    i64 n=field_length(5);VisorBytes word=field(5,n);
    if(n==4&&word.bytes[0]==104&&word.bytes[1]==101&&word.bytes[2]==108&&word.bytes[3]==100){1}else{
        if(n==6&&word.bytes[0]==114&&word.bytes[1]==101&&word.bytes[2]==99&&word.bytes[3]==111&&word.bytes[4]==105&&word.bytes[5]==108){2}else{0}
    }
};
bool(*VisorBytes,i64,i64) following_cased=fn(p,i,n){
    if(i>=n){false}else{
        i64 stride=scalar_len(byte(p,i));i64 c=scalar(p,i,stride);
        if(ucd.ignored(c)!=0){following_cased(p,i+stride,n)}else{ucd.cased(c)!=0}
    }
};
i64(i64,*VisorBytes,i64,i64,bool) case_scalar=fn(c,p,next,end,previous_cased){
    if(c==931&&previous_cased&&!following_cased(p,next,end)){962}else{c+ucd.delta(c)}
};
bool(*VisorBytes,i64,i64,bool,bool,*VisorBytes,i64,i64,bool,bool) equal_lower=fn(a,i,n,pre_a,dot_a,b,j,m,pre_b,dot_b){
    bool end_a=i>=n&&!dot_a;bool end_b=j>=m&&!dot_b;
    if(end_a||end_b){end_a&&end_b}else{
        i64 len_a=if(dot_a){0}else{scalar_len(byte(a,i))};
        i64 len_b=if(dot_b){0}else{scalar_len(byte(b,j))};
        i64 ca=if(dot_a){775}else{scalar(a,i,len_a)};
        i64 cb=if(dot_b){775}else{scalar(b,j,len_b)};
        i64 next_a=i+len_a;i64 next_b=j+len_b;
        if(case_scalar(ca,a,next_a,n,pre_a)!=case_scalar(cb,b,next_b,m,pre_b)){false}else{
            bool seen_a=if(dot_a||ucd.ignored(ca)!=0){pre_a}else{ucd.cased(ca)!=0};
            bool seen_b=if(dot_b||ucd.ignored(cb)!=0){pre_b}else{ucd.cased(cb)!=0};
            equal_lower(a,next_a,n,seen_a,ca==304,b,next_b,m,seen_b,cb==304)
        }
    }
};
bool(i32,i32) same_prompt=fn(a,b){
    i64 a_n=field_size(a);i64 b_n=field_size(b);
    if(a_n<0||b_n<0){false}else{
        VisorBytes first=field(a,a_n);VisorBytes second=field(b,b_n);
        i64 a_start=trim_start(&first,a_n,0);i64 b_start=trim_start(&second,b_n,0);
        i64 a_end=trim_end(&first,a_n,a_start,a_start);
        i64 b_end=trim_end(&second,b_n,b_start,b_start);
        bool equal=equal_lower(&first,a_start,a_end,false,false,&second,b_start,b_end,false,false);
        equal
    }
};
i32(i32,i32) visor_same_prompt=fn(a,b){if(same_prompt(a,b)){1}else{0}};
unit(f64,f64,f64,f64,bool,bool) route_panel=fn(w,h,sw,sh,low,portrait){
    i32 contact=contact_mode();
    scrim(0,"rgba(3,18,27,0.86)",w,h);
    path_stroke(1,sw,sh,7,0);
    styled_edge(2,sw,sh,8,0);
    styled_dot(7.0,token(0,1)-2.0,1.2,4,contact);
    if(nonempty(0)){
        paint_field(0,token(0,0),token(0,1),token(0,2),token(0,3),span(0,w),1,0,true);
    };
    i64 title_n=field_length(1);VisorBytes title=field(1,title_n);
    f64 titles=paint_block(&title,title_n,1,w,h,low,0.0,3,contact,-1,0.0,false);
    i32 help_slot=if(contact!=0){19+contact}else{
        if((portrait&&nonempty(3))||!nonempty(2)){3}else{2}
    };
    i64 help_n=field_length(help_slot);VisorBytes help=field(help_slot,help_n);
    i64 prompt_n=field_length(4);VisorBytes prompt=field(4,prompt_n);
    i64 help_start=trim_start(&help,help_n,0);i64 help_len=trim_end(&help,help_n,help_start,help_start)-help_start;
    i64 prompt_start=trim_start(&prompt,prompt_n,0);i64 prompt_len=trim_end(&prompt,prompt_n,prompt_start,prompt_start)-prompt_start;
    help.start=help_start;
    prompt.start=prompt_start;
    bool show=contact==0&&prompt_len>0&&!same_prompt(help_slot,4);
    f64 start=type_value(1,1,w,titles,0.0,low);
    f64 lines=paint_block(&help,help_len,2,w,h,low,titles,1,0,9,start,show);
    f64 y=type_value(1,1,w,titles,lines,low);
    if(show&&y<=h-6.0){
        paint(&!prompt,prompt_len,token(0,0),y,12.0,710.0,span(1,w),0,0,false);
    };

};
unit(f64,f64,f64,f64) alert_panel=fn(w,h,sw,sh){
    if(nonempty(6)){
        i32 contact=contact_mode();
        scrim(0,"rgba(3,18,27,0.94)",w,h);
        styled_edge(4,sw,sh,9,0);
        paint_field(6,token(8,0),token(8,1),panel.art(2,3,core.sint_to_float<f64>(contact),0.0,0.0,0.0),
            panel.art(2,4,core.sint_to_float<f64>(contact),0.0,0.0,0.0),span(6,w),2,0,false);
    };
};
unit(i32,f64,f64,f64,f64,i32,i32,i32,f64) visor_panel=fn(tile,w,h,sw,sh,low,portrait,burn,ratio){
    if(tile==0){route_panel(w,h,sw,sh,low!=0,portrait!=0);};
    if(tile==1){status_panel(w,h,low!=0,burn!=0,ratio);};
    if(tile==2){alert_panel(w,h,sw,sh);};
};
%%end
