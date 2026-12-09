%%start
audio=namespace orbital "single_browser_audio.w";
unit(i32) start_audio=fn(source){audio.start(source);};
i32() audio_status=fn{audio.status()};
unit(i32,i32) browser_event=fn(tag,value){audio.event(tag,value);};
unit(i32,i32) sound_caption=fn(a,b){audio.caption(a,b);};
unit(i32,i32) sound_haptic_kind=fn(a,b){audio.haptic_kind(a,b);};
unit(f64) sound_continuous=fn(a){audio.continuous(a);};
i32() sound_count=fn{audio.count()};
f64() sound_clock=fn{audio.clock()};
i32(i32,f64,f64,f64,i32) sound_cue=fn(a,b,c,d,e){audio.cue(a,b,c,d,e)};
unit(i32,i32,i32) sound_pcm=fn(a,b,c){audio.pcm(a,b,c);};
unit(i32,i32) sound_switch_apply=fn(a,b){audio.switch_apply(a,b);};
unit() sound_switch_activate=fn{audio.switch_activate();};
unit(i32,i32) sound_preference_select=fn(a,b){audio.preference_select(a,b);};
i32() sound_preference_length=fn{audio.preference_length()};
i32(i32) sound_preference_at=fn(a){audio.preference_at(a)};
unit(i32,i32,i32,i32) sound_preference_write=fn(a,b,c,d){audio.preference_write(a,b,c,d);};
unit(i32,i32,f64) sound_loop_effect=fn(a,b,c){audio.loop_effect(a,b,c);};
unit(i32,i32,f64,f64) sound_voice_effect=fn(a,b,c,d){audio.voice_effect(a,b,c,d);};
i32(i32) sound_input_at=fn(a){audio.input_at(a)};
%%end
