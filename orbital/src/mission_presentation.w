%%start
std = namespace std "bootstrap.w";
bridge=extern wasm "mission_view" { unsafe unit(*?u8,i32) mission_prompt; unsafe unit(*?u8,u32) mission_copy; unsafe unit(*?u8,u32) mission_metric_text; unit(i64) mission_metric_integer; };
struct copy Query {
 i32 code; i32 mounted; i32 job; i32 target; i32 power_phase; i32 power_site; i32 power_ready;
 i32 intercept_phase; i32 fixture; i32 bearing;
 bool reachable; bool power_waits_for_relay; bool coarse; bool pointer; bool latch; bool cartridge; bool fill;
 f64 distance; f64 reseat_gap; f64 reseat_speed; f64 reach; f64 relative; f64 closing;
}
struct copy Row { i32 objective; i32 help; i32 compact; i32 prompt; i32 target; }
Row[148] row_catalog=[
 {.objective=0;.help=0;.compact=0;.prompt=0;.target=0;},
 {.objective=2;.help=3;.compact=4;.prompt=5;.target=0;},
 {.objective=2;.help=3;.compact=4;.prompt=0;.target=0;},
 {.objective=2;.help=3;.compact=4;.prompt=6;.target=0;},
 {.objective=7;.help=8;.compact=9;.prompt=10;.target=0;},
 {.objective=7;.help=8;.compact=9;.prompt=11;.target=0;},
 {.objective=12;.help=13;.compact=14;.prompt=15;.target=0;},
 {.objective=12;.help=16;.compact=14;.prompt=15;.target=0;},
 {.objective=17;.help=18;.compact=19;.prompt=0;.target=0;},
 {.objective=17;.help=20;.compact=19;.prompt=0;.target=0;},
 {.objective=17;.help=21;.compact=19;.prompt=0;.target=0;},
 {.objective=17;.help=22;.compact=19;.prompt=0;.target=0;},
 {.objective=17;.help=23;.compact=19;.prompt=0;.target=0;},
 {.objective=17;.help=24;.compact=19;.prompt=0;.target=0;},
 {.objective=17;.help=25;.compact=26;.prompt=0;.target=0;},
 {.objective=17;.help=27;.compact=28;.prompt=0;.target=0;},
 {.objective=29;.help=30;.compact=31;.prompt=32;.target=0;},
 {.objective=33;.help=30;.compact=31;.prompt=32;.target=0;},
 {.objective=34;.help=30;.compact=31;.prompt=32;.target=0;},
 {.objective=35;.help=30;.compact=31;.prompt=32;.target=0;},
 {.objective=36;.help=37;.compact=38;.prompt=5;.target=0;},
 {.objective=36;.help=39;.compact=38;.prompt=47;.target=0;},
 {.objective=36;.help=40;.compact=38;.prompt=5;.target=0;},
 {.objective=36;.help=41;.compact=38;.prompt=47;.target=0;},
 {.objective=36;.help=42;.compact=38;.prompt=6;.target=0;},
 {.objective=36;.help=39;.compact=38;.prompt=48;.target=0;},
 {.objective=36;.help=43;.compact=38;.prompt=6;.target=0;},
 {.objective=36;.help=41;.compact=38;.prompt=48;.target=0;},
 {.objective=44;.help=45;.compact=46;.prompt=47;.target=0;},
 {.objective=44;.help=45;.compact=46;.prompt=48;.target=0;},
 {.objective=49;.help=50;.compact=51;.prompt=5;.target=0;},
 {.objective=49;.help=50;.compact=51;.prompt=6;.target=0;},
 {.objective=52;.help=53;.compact=51;.prompt=5;.target=0;},
 {.objective=52;.help=53;.compact=51;.prompt=6;.target=0;},
 {.objective=54;.help=55;.compact=56;.prompt=57;.target=0;},
 {.objective=54;.help=55;.compact=56;.prompt=58;.target=0;},
 {.objective=17;.help=59;.compact=60;.prompt=61;.target=0;},
 {.objective=17;.help=59;.compact=60;.prompt=61;.target=1;},
 {.objective=62;.help=63;.compact=64;.prompt=65;.target=0;},
 {.objective=62;.help=63;.compact=64;.prompt=65;.target=1;},
 {.objective=62;.help=66;.compact=64;.prompt=67;.target=0;},
 {.objective=62;.help=66;.compact=64;.prompt=67;.target=1;},
 {.objective=68;.help=69;.compact=70;.prompt=71;.target=0;},
 {.objective=68;.help=72;.compact=73;.prompt=71;.target=0;},
 {.objective=12;.help=74;.compact=75;.prompt=15;.target=0;},
 {.objective=12;.help=76;.compact=75;.prompt=15;.target=0;},
 {.objective=77;.help=78;.compact=79;.prompt=0;.target=0;},
 {.objective=80;.help=78;.compact=79;.prompt=0;.target=1;},
 {.objective=81;.help=78;.compact=79;.prompt=0;.target=1;},
 {.objective=82;.help=78;.compact=79;.prompt=0;.target=1;},
 {.objective=77;.help=83;.compact=84;.prompt=0;.target=0;},
 {.objective=80;.help=83;.compact=84;.prompt=0;.target=1;},
 {.objective=81;.help=83;.compact=84;.prompt=0;.target=1;},
 {.objective=82;.help=83;.compact=84;.prompt=0;.target=1;},
 {.objective=77;.help=85;.compact=86;.prompt=0;.target=0;},
 {.objective=80;.help=85;.compact=86;.prompt=0;.target=1;},
 {.objective=81;.help=85;.compact=86;.prompt=0;.target=1;},
 {.objective=82;.help=85;.compact=86;.prompt=0;.target=1;},
 {.objective=87;.help=88;.compact=89;.prompt=90;.target=0;},
 {.objective=87;.help=88;.compact=89;.prompt=91;.target=0;},
 {.objective=87;.help=88;.compact=89;.prompt=92;.target=0;},
 {.objective=93;.help=94;.compact=95;.prompt=96;.target=0;},
 {.objective=93;.help=94;.compact=95;.prompt=96;.target=1;},
 {.objective=93;.help=94;.compact=95;.prompt=97;.target=0;},
 {.objective=93;.help=94;.compact=95;.prompt=97;.target=1;},
 {.objective=98;.help=99;.compact=100;.prompt=101;.target=0;},
 {.objective=98;.help=99;.compact=100;.prompt=102;.target=0;},
 {.objective=98;.help=99;.compact=100;.prompt=101;.target=1;},
 {.objective=98;.help=99;.compact=100;.prompt=102;.target=1;},
 {.objective=98;.help=99;.compact=100;.prompt=103;.target=0;},
 {.objective=98;.help=99;.compact=100;.prompt=103;.target=1;},
 {.objective=104;.help=105;.compact=106;.prompt=107;.target=0;},
 {.objective=104;.help=105;.compact=106;.prompt=107;.target=1;},
 {.objective=108;.help=109;.compact=110;.prompt=107;.target=0;},
 {.objective=108;.help=109;.compact=110;.prompt=107;.target=1;},
 {.objective=111;.help=112;.compact=113;.prompt=114;.target=0;},
 {.objective=115;.help=116;.compact=117;.prompt=5;.target=0;},
 {.objective=111;.help=112;.compact=113;.prompt=118;.target=0;},
 {.objective=115;.help=116;.compact=117;.prompt=6;.target=0;},
 {.objective=119;.help=120;.compact=121;.prompt=122;.target=0;},
 {.objective=119;.help=123;.compact=124;.prompt=5;.target=0;},
 {.objective=119;.help=120;.compact=121;.prompt=125;.target=0;},
 {.objective=119;.help=123;.compact=124;.prompt=6;.target=0;},
 {.objective=126;.help=127;.compact=128;.prompt=129;.target=0;},
 {.objective=130;.help=131;.compact=132;.prompt=133;.target=0;},
 {.objective=130;.help=131;.compact=132;.prompt=134;.target=0;},
 {.objective=135;.help=136;.compact=137;.prompt=0;.target=0;},
 {.objective=138;.help=139;.compact=140;.prompt=141;.target=0;},
 {.objective=138;.help=139;.compact=140;.prompt=142;.target=0;},
 {.objective=143;.help=144;.compact=145;.prompt=0;.target=0;},
 {.objective=146;.help=147;.compact=148;.prompt=0;.target=0;},
 {.objective=149;.help=150;.compact=151;.prompt=0;.target=0;},
 {.objective=152;.help=153;.compact=154;.prompt=0;.target=0;},
 {.objective=155;.help=156;.compact=0;.prompt=0;.target=0;},
 {.objective=157;.help=158;.compact=0;.prompt=0;.target=0;},
 {.objective=159;.help=160;.compact=0;.prompt=0;.target=0;},
 {.objective=0;.help=0;.compact=0;.prompt=0;.target=0;},
 {.objective=161;.help=162;.compact=0;.prompt=0;.target=0;},
 {.objective=163;.help=164;.compact=0;.prompt=0;.target=0;},
 {.objective=165;.help=166;.compact=166;.prompt=0;.target=0;},
 {.objective=167;.help=168;.compact=169;.prompt=0;.target=0;},
 {.objective=165;.help=170;.compact=170;.prompt=171;.target=0;},
 {.objective=165;.help=172;.compact=173;.prompt=171;.target=0;},
 {.objective=165;.help=174;.compact=174;.prompt=171;.target=0;},
 {.objective=165;.help=175;.compact=175;.prompt=171;.target=0;},
 {.objective=176;.help=177;.compact=177;.prompt=178;.target=0;},
 {.objective=176;.help=177;.compact=177;.prompt=179;.target=0;},
 {.objective=12;.help=180;.compact=181;.prompt=5;.target=0;},
 {.objective=182;.help=183;.compact=184;.prompt=185;.target=0;},
 {.objective=186;.help=187;.compact=188;.prompt=185;.target=0;},
 {.objective=189;.help=190;.compact=191;.prompt=185;.target=0;},
 {.objective=192;.help=193;.compact=194;.prompt=195;.target=0;},
 {.objective=196;.help=197;.compact=198;.prompt=0;.target=0;},
 {.objective=54;.help=199;.compact=200;.prompt=57;.target=0;},
 {.objective=201;.help=202;.compact=203;.prompt=0;.target=0;},
 {.objective=204;.help=205;.compact=205;.prompt=0;.target=0;},
 {.objective=182;.help=206;.compact=184;.prompt=185;.target=0;},
 {.objective=182;.help=183;.compact=184;.prompt=207;.target=0;},
 {.objective=186;.help=187;.compact=188;.prompt=207;.target=0;},
 {.objective=189;.help=190;.compact=191;.prompt=207;.target=0;},
 {.objective=182;.help=206;.compact=184;.prompt=207;.target=0;},
 {.objective=54;.help=199;.compact=200;.prompt=0;.target=0;},
 {.objective=12;.help=180;.compact=181;.prompt=6;.target=0;},
 {.objective=192;.help=193;.compact=194;.prompt=208;.target=0;},
 {.objective=54;.help=199;.compact=200;.prompt=209;.target=0;},
 {.objective=0;.help=210;.compact=211;.prompt=0;.target=0;},
 {.objective=0;.help=212;.compact=213;.prompt=0;.target=0;},
 {.objective=0;.help=214;.compact=215;.prompt=0;.target=0;},
 {.objective=0;.help=216;.compact=217;.prompt=0;.target=0;},
 {.objective=0;.help=218;.compact=219;.prompt=0;.target=0;},
 {.objective=0;.help=220;.compact=221;.prompt=0;.target=0;},
 {.objective=0;.help=222;.compact=223;.prompt=0;.target=0;},
 {.objective=0;.help=224;.compact=225;.prompt=0;.target=0;},
 {.objective=0;.help=226;.compact=227;.prompt=0;.target=0;},
 {.objective=0;.help=228;.compact=211;.prompt=0;.target=0;},
 {.objective=0;.help=229;.compact=215;.prompt=0;.target=0;},
 {.objective=0;.help=230;.compact=217;.prompt=0;.target=0;},
 {.objective=0;.help=231;.compact=232;.prompt=0;.target=0;},
 {.objective=0;.help=233;.compact=227;.prompt=0;.target=0;},
 {.objective=0;.help=234;.compact=211;.prompt=0;.target=0;},
 {.objective=0;.help=235;.compact=215;.prompt=0;.target=0;},
 {.objective=0;.help=236;.compact=217;.prompt=0;.target=0;},
 {.objective=0;.help=237;.compact=238;.prompt=0;.target=0;},
 {.objective=0;.help=239;.compact=227;.prompt=0;.target=0;},
 {.objective=0;.help=240;.compact=241;.prompt=242;.target=0;},
 {.objective=0;.help=243;.compact=244;.prompt=242;.target=0;},
 {.objective=0;.help=240;.compact=241;.prompt=245;.target=0;},
 {.objective=0;.help=243;.compact=244;.prompt=245;.target=0;}
];
unit(std.utf8) emit_caption=fn(text){unsafe {bridge.mission_copy(text.data,core.int_trunc<u32>(text.length));};};
std.utf8 caption_77_0="undefined station · ";
std.utf8 caption_77_1=" m";
std.utf8 caption_80_0="Cooling station · ";
std.utf8 caption_80_1=" m";
std.utf8 caption_81_0="Relay station · ";
std.utf8 caption_81_1=" m";
std.utf8 caption_82_0="Power station · ";
std.utf8 caption_82_1=" m";
std.utf8 caption_171_1=" cm offset · ";
std.utf8 caption_171_2=" m/s";
std.utf8 caption_185_1=" m to glove · ";
std.utf8 caption_185_2=" m/s relative";
std.utf8 caption_207_1=" cm to glove · ";
std.utf8 caption_207_2=" m/s relative";

unit() publish_copy=fn{
 emit_caption("\n");
 emit_caption("EVA / NETWORK SERVICE\n");
 emit_caption("Maintenance complete\n");
 emit_caption("Power is restored. Stay at the berth to refill, or release to fly freely.\n");
 emit_caption("Power restored\n");
 emit_caption("Shift+E to release.\n");
 emit_caption("Tap “Release berth”.\n");
 emit_caption("Release from Kestrel\n");
 emit_caption("Kit secured. Use the console again to push outboard. The cooling station is your first stop.\n");
 emit_caption("Push off from the console\n");
 emit_caption("Press Space at the console.\n");
 emit_caption("Tap the highlighted console.\n");
 emit_caption("Inbound debris\n");
 emit_caption("Release the berth. Hold G near the object, match its drift, then thrust sideways.\n");
 emit_caption("Release, grab, thrust sideways\n");
 emit_caption("Follow the visor warning.\n");
 emit_caption("Tap “Release berth”. Hold “Hold to grab” when close and moving together, then thrust sideways.\n");
 emit_caption("Relay dish missing\n");
 emit_caption("Shift+E to release, move closer to the dish dial, and dock again. Then restore the dish while docked.\n");
 emit_caption("Repair the relay dish\n");
 emit_caption("Use the dish dial within reach. Then restore the dish while docked.\n");
 emit_caption("Shift+E to release, move closer to the dish lock, and dock again. Then restore the dish while docked.\n");
 emit_caption("Use the dish lock within reach. Then restore the dish while docked.\n");
 emit_caption("Tap “Release berth”, move closer to the dish dial, and dock again. Then restore the dish while docked.\n");
 emit_caption("Tap “Release berth”, move closer to the dish lock, and dock again. Then restore the dish while docked.\n");
 emit_caption("Press R while docked to restore the dish.\n");
 emit_caption("Press R\n");
 emit_caption("Tap “Install dish” while docked to restore the dish.\n");
 emit_caption("Tap “Install dish”\n");
 emit_caption("undefined berth secured\n");
 emit_caption("Use the same coupler again to refill propellant and oxygen.\n");
 emit_caption("Use the coupler to refill\n");
 emit_caption("Refill at the docked coupler.\n");
 emit_caption("Cooling berth secured\n");
 emit_caption("Relay berth secured\n");
 emit_caption("Power berth secured\n");
 emit_caption("Service the relay\n");
 emit_caption("Shift+E to release, move closer to the dish dial, and dock again. For interception, release first and look down and outboard.\n");
 emit_caption("Adjust and lock the dish\n");
 emit_caption("Use the dish dial within reach. For interception, release first and look down and outboard.\n");
 emit_caption("Shift+E to release, move closer to the dish lock, and dock again. For interception, release first and look down and outboard.\n");
 emit_caption("Use the dish lock within reach. For interception, release first and look down and outboard.\n");
 emit_caption("Tap “Release berth”, move closer to the dish dial, and dock again. For interception, release first and look down and outboard.\n");
 emit_caption("Tap “Release berth”, move closer to the dish lock, and dock again. For interception, release first and look down and outboard.\n");
 emit_caption("Restore power\n");
 emit_caption("Seat the isolator, then throw the breaker.\n");
 emit_caption("Seat the isolator and throw the breaker\n");
 emit_caption("Press Space at the service controls.\n");
 emit_caption("Tap a service control within reach.\n");
 emit_caption("Ready for the relay\n");
 emit_caption("Release the berth, then follow the visor marker to Relay.\n");
 emit_caption("Release for Relay\n");
 emit_caption("Ready for the power station\n");
 emit_caption("After Relay, follow the direction cue to Power and use its isolator and breaker.\n");
 emit_caption("Deflect the debris\n");
 emit_caption("Thrust sideways to move the object away from the relay before letting go.\n");
 emit_caption("Thrust sideways\n");
 emit_caption("Release G to let go.\n");
 emit_caption("Lift your finger to let go.\n");
 emit_caption("Return to the relay coupler. Dock, adjust the dish dial, and lock it before restoring the dish.\n");
 emit_caption("Dock at the relay for repair\n");
 emit_caption("Use the relay coupler within reach.\n");
 emit_caption("Power station\n");
 emit_caption("Continue to the power station, or press b for another pass.\n");
 emit_caption("Continue to Power\n");
 emit_caption("Press B for another pass.\n");
 emit_caption("Continue to the power station, or tap “start interception” for another pass.\n");
 emit_caption("Tap “Start interception” for another pass.\n");
 emit_caption("Relay interception\n");
 emit_caption("Check the open space below the berth. Press B when ready, follow the visor, and match the object's drift.\n");
 emit_caption("Press B\n");
 emit_caption("Look below the relay.\n");
 emit_caption("Check the open space below the berth. Tap “Start interception” when ready, follow the visor, and match the object's drift.\n");
 emit_caption("Tap “Start interception”\n");
 emit_caption("Match drift and hold G when close.\n");
 emit_caption("Hold to grab when close\n");
 emit_caption("Match drift and hold “Hold to grab” when close.\n");
 emit_caption(caption_77_0); emit_caption("{0:0}"); emit_caption(caption_77_1); emit_caption("\n");
 emit_caption("Follow the visor to the marked station.\n");
 emit_caption("Transfer at 1×\n");
 emit_caption(caption_80_0); emit_caption("{0:0}"); emit_caption(caption_80_1); emit_caption("\n");
 emit_caption(caption_81_0); emit_caption("{0:0}"); emit_caption(caption_81_1); emit_caption("\n");
 emit_caption(caption_82_0); emit_caption("{0:0}"); emit_caption(caption_82_1); emit_caption("\n");
 emit_caption("Slow down before selecting the coupler.\n");
 emit_caption("Slow for docking\n");
 emit_caption("Get close to the front of the coupler and use it to dock.\n");
 emit_caption("Use the coupler\n");
 emit_caption("Collect the coolant cartridge\n");
 emit_caption("The filled cartridge is drifting out of the compartment. Approach gently and wait for the blue outline.\n");
 emit_caption("Collect cartridge\n");
 emit_caption("Watch just below the lever as the cartridge coasts out.\n");
 emit_caption("Click the cartridge or press Space.\n");
 emit_caption("Tap the blue cartridge.\n");
 emit_caption("Seat the coolant cartridge\n");
 emit_caption("Fit the Kestrel cartridge into Cooling’s open socket.\n");
 emit_caption("Seat the cartridge\n");
 emit_caption("Press Space at the socket.\n");
 emit_caption("Tap the socket.\n");
 emit_caption("Lock the coolant cartridge\n");
 emit_caption("Close the latch. Cooling restarts only when the cartridge is secured.\n");
 emit_caption("Lock the cartridge\n");
 emit_caption("Move closer to the latch.\n");
 emit_caption("Press Space to lock it.\n");
 emit_caption("Tap “Lock cartridge”.\n");
 emit_caption("Deliver the coolant cartridge\n");
 emit_caption("Take the cartridge to Cooling. Dock at the coupler, use it again to refill, then seat and lock the cartridge.\n");
 emit_caption("Deliver to Cooling\n");
 emit_caption("Dock with the front coupler.\n");
 emit_caption("Return to Cooling\n");
 emit_caption("The cartridge is seated. Dock again to close its latch.\n");
 emit_caption("Return to lock it\n");
 emit_caption("Find the replacement dish\n");
 emit_caption("Look under the relay. Pick up the dish, not the keyboard.\n");
 emit_caption("Check the equipment below the relay\n");
 emit_caption("Press Space near the dish.\n");
 emit_caption("Replacement dish missing\n");
 emit_caption("Release the berth. Look under the relay for the replacement dish among the loose equipment.\n");
 emit_caption("Explore below the relay\n");
 emit_caption("Tap the dish when close.\n");
 emit_caption("Wrong part\n");
 emit_caption("Drop the keyboard and pick up the dish under the relay.\n");
 emit_caption("Ditch the keyboard\n");
 emit_caption("Press Q to drop the keyboard.\n");
 emit_caption("Release the berth, then drop the keyboard. Pick up the dish under Relay.\n");
 emit_caption("Release, then drop the keyboard\n");
 emit_caption("Tap “Drop part”.\n");
 emit_caption("Approach the fill control\n");
 emit_caption("Follow the marker around the rail. The control lights blue when you can use it.\n");
 emit_caption("Get within reach of the fill control\n");
 emit_caption("Move closer until it lights blue.\n");
 emit_caption("Fill the coolant cartridge\n");
 emit_caption("Use the blue control to pump coolant into the cartridge.\n");
 emit_caption("Use the blue fill control\n");
 emit_caption("Click it or press Space.\n");
 emit_caption("Tap the blue control.\n");
 emit_caption("Filling coolant\n");
 emit_caption("Watch the coolant rise in the cartridge above the fill control.\n");
 emit_caption("Wait for the chamber to fill\n");
 emit_caption("Open the cargo compartment\n");
 emit_caption("The cartridge is in the forward hatch. Use the adjacent release lever.\n");
 emit_caption("Use the forward release lever\n");
 emit_caption("Click it or press Space within reach.\n");
 emit_caption("Tap it when blue.\n");
 emit_caption("Releasing the cartridge\n");
 emit_caption("Watch the port just below the lever. The cartridge will coast out slowly.\n");
 emit_caption("Watch the open compartment\n");
 emit_caption("Transferring coolant\n");
 emit_caption("The cartridge is moving through the enclosed cargo tunnel. Follow it to the forward release lever.\n");
 emit_caption("Follow the tunnel to the forward lever.\n");
 emit_caption("Clear the Kestrel\n");
 emit_caption("Cross the open lane beside the ship. Hold your depth until you clear the hull.\n");
 emit_caption("Strafe beside the hull\n");
 emit_caption("Leave the Kestrel\n");
 emit_caption("Follow the marker around the outer edge before turning toward Cooling.\n");
 emit_caption("Fly past the outer edge\n");
 emit_caption("Isolate Power\n");
 emit_caption("Open the breaker before touching the module.\n");
 emit_caption("Unlatch the module\n");
 emit_caption("Pull the physical release latch.\n");
 emit_caption("Recover the module\n");
 emit_caption("Grab the loose module when it glows blue.\n");
 emit_caption("Restore Power\n");
 emit_caption("Close the breaker after the module is seated.\n");
 emit_caption("All stations restored\n");
 emit_caption("Cooling, Relay, and Power are ready.\n");
 emit_caption("Reseat the module\n");
 emit_caption("Follow the socket marker.\n");
 emit_caption("Release the berth\n");
 emit_caption("You’re tethered. Release berth before moving the module.\n");
 emit_caption("Release berth to move the module.\n");
 emit_caption("Move toward the socket.\n");
 emit_caption("{0:0}"); emit_caption(caption_171_1); emit_caption("{1:2}"); emit_caption(caption_171_2); emit_caption("\n");
 emit_caption("Move around the obstruction for a clear view.\n");
 emit_caption("Get a clear view of the socket.\n");
 emit_caption("Bring the module within 6 cm.\n");
 emit_caption("Steady the module to 0.20 m/s or less.\n");
 emit_caption("Socket aligned\n");
 emit_caption("Module aligned and steady.\n");
 emit_caption("Press Space or click the latch.\n");
 emit_caption("Tap the socket latch.\n");
 emit_caption("Release the berth first. Follow the warning to the incoming debris.\n");
 emit_caption("Release berth before intercepting.\n");
 emit_caption("Close the gap\n");
 emit_caption("Follow the warning and align your path with the debris.\n");
 emit_caption("Align your path with the incoming debris.\n");
 emit_caption("{0:1}"); emit_caption(caption_185_1); emit_caption("{1:2}"); emit_caption(caption_185_2); emit_caption("\n");
 emit_caption("Clear the path\n");
 emit_caption("Move around the structure so your glove has a clear path.\n");
 emit_caption("Move clear of the obstruction.\n");
 emit_caption("Match its drift\n");
 emit_caption("Use short burns to bring your motion in line with the object.\n");
 emit_caption("Match the object’s drift.\n");
 emit_caption("Within reach\n");
 emit_caption("Your glove can reach the debris at this drift.\n");
 emit_caption("Glove within reach.\n");
 emit_caption("Hold G to grab.\n");
 emit_caption("Glove extending\n");
 emit_caption("Keep holding while your glove extends.\n");
 emit_caption("Keep your grip held.\n");
 emit_caption("Thrust sideways away from the relay as you hold the debris.\n");
 emit_caption("Thrust sideways.\n");
 emit_caption("Glove slipped\n");
 emit_caption("Recover from the impact, then match its drift again.\n");
 emit_caption("Steady the suit after impact.\n");
 emit_caption("Oxygen depleted\n");
 emit_caption("The suit cannot grip.\n");
 emit_caption("Follow the debris trail, then match its drift.\n");
 emit_caption("{0:0}"); emit_caption(caption_207_1); emit_caption("{1:2}"); emit_caption(caption_207_2); emit_caption("\n");
 emit_caption("Hold “Hold to grab”.\n");
 emit_caption("Use Let go to release.\n");
 emit_caption("Move within 1.2 m of the coupler.\n");
 emit_caption("Close to 1.2 m\n");
 emit_caption("Thrust opposite your drift until speed is 0.3 m/s or less.\n");
 emit_caption("Thrust against drift\n");
 emit_caption("Approach the front of the coupler.\n");
 emit_caption("Use the front\n");
 emit_caption("Dock at Cooling before using the coupler.\n");
 emit_caption("Dock at Cooling first\n");
 emit_caption("The suit is out of oxygen. This berth cannot capture it.\n");
 emit_caption("No oxygen to dock\n");
 emit_caption("Bring the Kestrel cartridge to this socket.\n");
 emit_caption("Bring the cartridge\n");
 emit_caption("Seat the cartridge before locking the latch.\n");
 emit_caption("Seat cartridge first\n");
 emit_caption("This berth has already refilled the suit.\n");
 emit_caption("Suit already refilled\n");
 emit_caption("Move until the coupler is clear of the hull.\n");
 emit_caption("Find a clear approach\n");
 emit_caption("Move within 1.2 m of the cartridge socket.\n");
 emit_caption("Approach the front of the cartridge socket.\n");
 emit_caption("Dock at Cooling before using the cartridge socket.\n");
 emit_caption("The cartridge is already seated.\n");
 emit_caption("Cartridge already seated\n");
 emit_caption("Move until the cartridge socket is clear of the hull.\n");
 emit_caption("Move within 1.2 m of the latch.\n");
 emit_caption("Approach the front of the latch.\n");
 emit_caption("Dock at Cooling before using the latch.\n");
 emit_caption("The latch is already locked.\n");
 emit_caption("Latch already locked\n");
 emit_caption("Move until the latch is clear of the hull.\n");
 emit_caption("Release the berth. Move along the station front toward the marked socket, then dock again.\n");
 emit_caption("Release and dock nearer the socket.\n");
 emit_caption("Shift+E to release.\n");
 emit_caption("Release the berth. Move along the station front toward the marked latch, then dock again.\n");
 emit_caption("Release and dock nearer the latch.\n");
 emit_caption("Tap “Release berth”.\n");
 emit_caption("Turn around\n");
 emit_caption("Ahead\n");
 emit_caption("Look right\n");
 emit_caption("Look left\n");
 emit_caption("Look up\n");
 emit_caption("Look down\n");
 emit_caption("Release the berth before grabbing the loose module.\n");
 emit_caption("Relay service incomplete\n");
 emit_caption("Release the berth and return to Relay. Power unlocks after Relay is secured.");
};
i32(Query) base_1=fn(q){
 i32[4] choices=[1,1,2,3];choices[core.int_extend<u64>((if(q.coarse){2}else{0})+(if(q.mounted!=0){1}else{0}))]
};
i32(Query) base_2=fn(q){
 i32[2] choices=[4,5];choices[core.int_extend<u64>(if(q.coarse){1}else{0})]
};
i32(Query) base_3=fn(q){
 i32[2] choices=[6,7];choices[core.int_extend<u64>(if(q.coarse){1}else{0})]
};
i32(Query) base_4=fn(q){
 i32[10] choices=[8,9,10,11,12,9,13,11,14,15];choices[core.int_extend<u64>(if(q.job==2){if(q.coarse){9}else{8}}else{(if(q.coarse){4}else{0})+(if(q.job==0){0}else{2})+(if(q.reachable){1}else{0})})]
};
i32(Query) base_5=fn(q){
 i32[4] choices=[16,17,18,19];choices[core.int_extend<u64>(q.mounted)]
};
i32(Query) base_6=fn(q){
 i32[8] choices=[20,21,22,23,24,25,26,27];choices[core.int_extend<u64>((if(q.coarse){4}else{0})+(if(q.job==0){0}else{2})+(if(q.reachable){1}else{0}))]
};
i32(Query) base_7=fn(q){
 i32[2] choices=[28,29];choices[core.int_extend<u64>(if(q.coarse){1}else{0})]
};
i32(Query) base_8=fn(q){
 i32[2] choices=[30,31];choices[core.int_extend<u64>(if(q.coarse){1}else{0})]
};
i32(Query) base_9=fn(q){
 i32[2] choices=[32,33];choices[core.int_extend<u64>(if(q.coarse){1}else{0})]
};
i32(Query) base_10=fn(q){
 i32[2] choices=[34,35];choices[core.int_extend<u64>(if(q.coarse){1}else{0})]
};
i32(Query) base_11=fn(q){
 i32[4] choices=[36,37,36,37];choices[core.int_extend<u64>((if(q.coarse){2}else{0})+(if(q.target!=0){1}else{0}))]
};
i32(Query) base_12=fn(q){
 i32[4] choices=[38,39,40,41];choices[core.int_extend<u64>((if(q.coarse){2}else{0})+(if(q.target!=0){1}else{0}))]
};
i32(Query) base_13=fn(q){
 i32[2] choices=[42,43];choices[core.int_extend<u64>(if(q.coarse){1}else{0})]
};
i32(Query) base_14=fn(q){
 i32[2] choices=[44,45];choices[core.int_extend<u64>(if(q.coarse){1}else{0})]
};
i32(Query) base_15=fn(q){
 i32[4] choices=[46,47,48,49];choices[core.int_extend<u64>(q.target)]
};
i32(Query) base_16=fn(q){
 i32[4] choices=[50,51,52,53];choices[core.int_extend<u64>(q.target)]
};
i32(Query) base_17=fn(q){
 i32[4] choices=[54,55,56,57];choices[core.int_extend<u64>(q.target)]
};
i32(Query) base_18=fn(q){
 i32[4] choices=[58,59,58,60];choices[core.int_extend<u64>((if(q.coarse){2}else{0})+(if(q.cartridge){1}else{0}))]
};
i32(Query) base_19=fn(q){
 i32[4] choices=[61,62,63,64];choices[core.int_extend<u64>((if(q.coarse){2}else{0})+(if(q.target!=0){1}else{0}))]
};
i32(Query) base_20=fn(q){
 i32[8] choices=[65,66,67,68,65,69,67,70];choices[core.int_extend<u64>((if(q.coarse){4}else{0})+(if(q.target!=0){2}else{0})+(if(q.latch){1}else{0}))]
};
i32(Query) base_21=fn(q){
 i32[4] choices=[71,72,71,72];choices[core.int_extend<u64>((if(q.coarse){2}else{0})+(if(q.target!=0){1}else{0}))]
};
i32(Query) base_22=fn(q){
 i32[4] choices=[73,74,73,74];choices[core.int_extend<u64>((if(q.coarse){2}else{0})+(if(q.target!=0){1}else{0}))]
};
i32(Query) base_23=fn(q){
 i32[4] choices=[75,76,77,78];choices[core.int_extend<u64>((if(q.coarse){2}else{0})+(if(q.mounted!=0){1}else{0}))]
};
i32(Query) base_24=fn(q){
 i32[4] choices=[79,80,81,82];choices[core.int_extend<u64>((if(q.coarse){2}else{0})+(if(q.mounted!=0){1}else{0}))]
};
i32(Query) base_25=fn(q){
 i32[4] choices=[83,84,83,85];choices[core.int_extend<u64>((if(q.coarse){2}else{0})+(if(q.fill){1}else{0}))]
};
i32(Query) base_27=fn(q){
 i32[2] choices=[87,88];choices[core.int_extend<u64>(if(q.coarse){1}else{0})]
};
i32(Query) base_caption=fn(q){
 i32 selection=0;
 if(q.code==1){selection=base_1(q);};
 if(q.code==2){selection=base_2(q);};
 if(q.code==3){selection=base_3(q);};
 if(q.code==4){selection=base_4(q);};
 if(q.code==5){selection=base_5(q);};
 if(q.code==6){selection=base_6(q);};
 if(q.code==7){selection=base_7(q);};
 if(q.code==8){selection=base_8(q);};
 if(q.code==9){selection=base_9(q);};
 if(q.code==10){selection=base_10(q);};
 if(q.code==11){selection=base_11(q);};
 if(q.code==12){selection=base_12(q);};
 if(q.code==13){selection=base_13(q);};
 if(q.code==14){selection=base_14(q);};
 if(q.code==15){selection=base_15(q);};
 if(q.code==16){selection=base_16(q);};
 if(q.code==17){selection=base_17(q);};
 if(q.code==18){selection=base_18(q);};
 if(q.code==19){selection=base_19(q);};
 if(q.code==20){selection=base_20(q);};
 if(q.code==21){selection=base_21(q);};
 if(q.code==22){selection=base_22(q);};
 if(q.code==23){selection=base_23(q);};
 if(q.code==24){selection=base_24(q);};
 if(q.code==25){selection=base_25(q);};
 if(q.code==26){selection=86;};
 if(q.code==27){selection=base_27(q);};
 if(q.code==28){selection=89;};
 if(q.code==29){selection=90;};
 if(q.code==30){selection=91;};
 if(q.code==31){selection=92;};
 selection
};

i32(i32) power=fn(selector){
 i32[6] rows=[93,94,95,96,97,98];rows[core.int_extend<u64>(selector)]
};
i32(i32) reseat=fn(selector){
 i32[14] rows=[99,100,101,102,103,104,105,99,100,101,102,103,104,106];rows[core.int_extend<u64>(selector)]
};
i32(i32) intercept=fn(selector){
 i32[160] rows=[0,107,108,109,110,111,112,113,114,115,0,107,116,109,110,111,112,113,114,115,0,107,117,118,119,111,112,113,114,115,0,107,120,118,119,111,112,113,114,115,0,107,108,109,110,111,112,121,114,115,0,107,116,109,110,111,112,121,114,115,0,107,117,118,119,111,112,121,114,115,0,107,120,118,119,111,112,121,114,115,0,122,108,109,110,123,112,124,114,115,0,122,116,109,110,123,112,124,114,115,0,122,117,118,119,123,112,124,114,115,0,122,120,118,119,123,112,124,114,115,0,122,108,109,110,123,112,121,114,115,0,122,116,109,110,123,112,121,114,115,0,122,117,118,119,123,112,121,114,115,0,122,120,118,119,123,112,121,114,115];rows[core.int_extend<u64>(selector)]
};
i32(i32) receipt=fn(selector){
 i32[30] rows=[0,125,126,127,128,129,130,131,132,133,0,134,126,135,136,129,130,131,137,138,0,139,126,140,141,129,130,131,142,143];rows[core.int_extend<u64>(selector)]
};
i32(i32) berth=fn(selector){
 i32[4] rows=[144,145,146,147];rows[core.int_extend<u64>(selector)]
};
i32(i32) bearing=fn(selector){
 i32[7] rows=[0,246,247,248,249,250,251];rows[core.int_extend<u64>(selector)]
};

f64(i32) real=fn(x){ core.sint_to_float<f64>(x) };
f64(f64) centimetres=fn(x){
 f64 cm=x*100.0-0.00000001;
 f64 low=real(core.float_to_sint_trunc<i32>(cm));
 if(low<cm){low+1.0}else{low}
};
i32 notice_row=0;
i32 notice_packet=0;
i32 notice_site=0;
f64 notice_until=0.0;
unit() clear=fn{notice_row=0;};
i32(i32,i32,i32,f64) accept=fn(result,site,packet,now){
 i32 key=0-result;
 i32 id=key>>4;
 i32 reason=key&15;
 if(result<0&&id>=101&&id<=103&&reason>0&&reason<10){
  notice_row=receipt((id-101)*10+reason);notice_site=site;
  notice_packet=packet;notice_until=now+2300.0;
  1
 }else{if(result>=100){clear();2}else{0}}
};
Row(Row,Row) replace_notice=fn(a,b){
 {.objective=a.objective;.help=b.help;.compact=b.compact;.prompt=b.prompt;.target=a.target;}
};
f64[9] prompt_row=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
i32(Query,i32,f64) present=fn(q,packet,now){
 i32 selected=base_caption(q);
 if(selected==0){0}else{
  Row value=row_catalog[core.int_extend<u64>(selected)];
  f64 n0=if(q.code>=15&&q.code<=17){q.distance}else{0.0};
  f64 n1=0.0;
  if((q.power_site==3||q.power_phase>=2)&&q.power_phase>=0&&q.power_phase<=5){
   if(q.power_waits_for_relay){
    value={.objective=253;.help=254;.compact=51;.prompt=if(q.coarse){6}else{5};.target=value.target;};
   }else{if(q.power_phase==2&&q.power_site!=0){
    Row next=row_catalog[95];
    value={.objective=next.objective;.help=252;.compact=167;.prompt=if(q.coarse){6}else{5};.target=value.target;};
   }else{if(q.power_phase==3){
    i32 tc=(if(q.coarse){7}else{0})+q.power_ready;
    value=row_catalog[core.int_extend<u64>(reseat(tc))];
    n0=centimetres(q.reseat_gap);n1=q.reseat_speed;
   }else{
    Row next=row_catalog[core.int_extend<u64>(power(q.power_phase))];
    value={.objective=next.objective;.help=next.help;.compact=0;.prompt=0;.target=value.target;};
   };};};
  };
  if(q.intercept_phase>0&&(q.code==3||q.code==10||q.code==14||q.intercept_phase==8)){
   bool is_cm=q.reach<0.5;
   i32 ti=(if(q.coarse){80}else{0})+(if(q.pointer){40}else{0})+
      (if(is_cm){20}else{0})+(if(q.closing< -0.06){10}else{0})+q.intercept_phase;
   value=row_catalog[core.int_extend<u64>(intercept(ti))];
   n0=if(is_cm){centimetres(q.reach)}else{q.reach};n1=q.relative;
  };
  if(notice_row!=0){
   if(now>=notice_until||q.power_site!=notice_site||packet!=notice_packet){clear();}
   else{value=replace_notice(value,row_catalog[core.int_extend<u64>(notice_row)]);};
  };
  if((q.code==19&&q.fixture== -102)||(q.code==20&&q.fixture== -103)){
   i32 tb=(if(q.coarse){2}else{0})+(q.code-19);
   value=replace_notice(value,row_catalog[core.int_extend<u64>(berth(tb))]);
  };
  i32 direction=if(value.target!=0){bearing(q.bearing)}else{0};
  prompt_row=[1.0,real(value.objective),real(value.help),real(value.compact),real(value.prompt),real(direction),if(q.code==2){0.0}else{1.0},n0,n1];
  unsafe {bridge.mission_prompt(core.pointer_cast<*?u8>(&?prompt_row[0]),9);};
  1
 }
};

unit(std.utf8) metric_text=fn(text){unsafe {bridge.mission_metric_text(text.data,core.int_trunc<u32>(text.length));};};
i32(i32,i32,i32) prompt_recipe=fn(lane,first_length,second_length){
 if(lane==0){5}else{if(lane==1){4}else{
  if(first_length!=0&&second_length!=0){metric_text(" · ");1}else{0}
 }}
};
unit(i64) metric_int=fn(n){bridge.mission_metric_integer(n);};
unit(i32,f64) metric_fixed=fn(digits,value){
 if(value>= -1000000000000.0&&value<=1000000000000.0){
   f64 v=if(value<0.0){0.0-value}else{value};
   if(value<0.0){metric_text("-");};
   i64 scale=if(digits==2){100}else{if(digits==1){10}else{1}};
   f64 sf=core.sint_to_float<f64>(scale);
   f64 product=v*sf;
   i64 floor=core.float_to_sint_trunc<i64>(product);
   f64 fraction=product-core.sint_to_float<f64>(floor);
   f64 divided=v*134217729.0;
   f64 hi=divided-(divided-v);
   f64 tail=v-hi;
   f64 error=(hi*sf-product)+tail*sf;
   i64 rounded=floor+(if(fraction>0.5||(fraction==0.5&&error>=0.0)){1}else{0});
   metric_int(rounded/scale);
   if(digits!=0){
     metric_text(".");
     i64 remainder=rounded%scale;
     if(digits==2&&remainder<10){metric_text("0");};
     metric_int(remainder);
   };
 }else{metric_text("—");};
};
i32(i32,f64,f64) render_metric=fn(code,n0,n1){
 if(code==77){ metric_text(caption_77_0); metric_fixed(0,n0); metric_text(caption_77_1); 1 }else{
 if(code==80){ metric_text(caption_80_0); metric_fixed(0,n0); metric_text(caption_80_1); 1 }else{
 if(code==81){ metric_text(caption_81_0); metric_fixed(0,n0); metric_text(caption_81_1); 1 }else{
 if(code==82){ metric_text(caption_82_0); metric_fixed(0,n0); metric_text(caption_82_1); 1 }else{
 if(code==171){ metric_fixed(0,n0); metric_text(caption_171_1); metric_fixed(2,n1); metric_text(caption_171_2); 1 }else{
 if(code==185){ metric_fixed(1,n0); metric_text(caption_185_1); metric_fixed(2,n1); metric_text(caption_185_2); 1 }else{
 if(code==207){ metric_fixed(0,n0); metric_text(caption_207_1); metric_fixed(2,n1); metric_text(caption_207_2); 1 }else{
 0
 } } } } } } }
};

%%end
