%%start
std = namespace std "bootstrap.w";
bridge=extern wasm "mission_view" { unsafe unit(*?u8,i32) mission_prompt; unsafe unit(*?u8,u32) mission_copy; unsafe unit(*?u8,u32,u32) mission_metric_text; unit(i32) mission_text_slot; };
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

std.utf8 mission_copy_catalog="\nEVA / NETWORK SERVICE\nMaintenance complete\nPower is restored. Stay at the berth to refill, or release to fly freely.\nPower restored\nShift+E to release.\nTap “Release berth”.\nRelease from Kestrel\nKit secured. Use the console again to push outboard. The cooling station is your first stop.\nPush off from the console\nPress Space at the console.\nTap the highlighted console.\nInbound debris\nRelease the berth. Hold G near the object, match its drift, then thrust sideways.\nRelease, grab, thrust sideways\nFollow the visor warning.\nTap “Release berth”. Hold “Hold to grab” when close and moving together, then thrust sideways.\nRelay dish missing\nShift+E to release, move closer to the dish dial, and dock again. Then restore the dish while docked.\nRepair the relay dish\nUse the dish dial within reach. Then restore the dish while docked.\nShift+E to release, move closer to the dish lock, and dock again. Then restore the dish while docked.\nUse the dish lock within reach. Then restore the dish while docked.\nTap “Release berth”, move closer to the dish dial, and dock again. Then restore the dish while docked.\nTap “Release berth”, move closer to the dish lock, and dock again. Then restore the dish while docked.\nPress R while docked to restore the dish.\nPress R\nTap “Install dish” while docked to restore the dish.\nTap “Install dish”\nundefined berth secured\nUse the same coupler again to refill propellant and oxygen.\nUse the coupler to refill\nRefill at the docked coupler.\nCooling berth secured\nRelay berth secured\nPower berth secured\nService the relay\nShift+E to release, move closer to the dish dial, and dock again. For interception, release first and look down and outboard.\nAdjust and lock the dish\nUse the dish dial within reach. For interception, release first and look down and outboard.\nShift+E to release, move closer to the dish lock, and dock again. For interception, release first and look down and outboard.\nUse the dish lock within reach. For interception, release first and look down and outboard.\nTap “Release berth”, move closer to the dish dial, and dock again. For interception, release first and look down and outboard.\nTap “Release berth”, move closer to the dish lock, and dock again. For interception, release first and look down and outboard.\nRestore power\nSeat the isolator, then throw the breaker.\nSeat the isolator and throw the breaker\nPress Space at the service controls.\nTap a service control within reach.\nReady for the relay\nRelease the berth, then follow the visor marker to Relay.\nRelease for Relay\nReady for the power station\nAfter Relay, follow the direction cue to Power and use its isolator and breaker.\nDeflect the debris\nThrust sideways to move the object away from the relay before letting go.\nThrust sideways\nRelease G to let go.\nLift your finger to let go.\nReturn to the relay coupler. Dock, adjust the dish dial, and lock it before restoring the dish.\nDock at the relay for repair\nUse the relay coupler within reach.\nPower station\nContinue to the power station, or press b for another pass.\nContinue to Power\nPress B for another pass.\nContinue to the power station, or tap “start interception” for another pass.\nTap “Start interception” for another pass.\nRelay interception\nCheck the open space below the berth. Press B when ready, follow the visor, and match the object's drift.\nPress B\nLook below the relay.\nCheck the open space below the berth. Tap “Start interception” when ready, follow the visor, and match the object's drift.\nTap “Start interception”\nMatch drift and hold G when close.\nHold to grab when close\nMatch drift and hold “Hold to grab” when close.\nundefined station · {0:0} m\nFollow the visor direction to the station.\nTransfer at 1×\nCooling station · {0:0} m\nRelay station · {0:0} m\nPower station · {0:0} m\nSlow down before selecting the coupler.\nSlow for docking\nGet close to the front of the coupler and use it to dock.\nUse the coupler\nCollect the coolant cartridge\nThe filled cartridge is drifting out of the compartment. Approach gently and wait for the blue outline.\nCollect cartridge\nWatch just below the lever as the cartridge coasts out.\nClick the cartridge or press Space.\nTap the blue cartridge.\nSeat the coolant cartridge\nAim at the open socket beside the coupler to seat the cartridge.\nSeat the cartridge\nClick the blue socket or press Space to seat the cartridge.\nTap the blue socket to seat the cartridge.\nLock the coolant cartridge\nClose the latch. Cooling restarts only when the cartridge is secured.\nLock the cartridge\nMove closer to the latch.\nPress Space to lock it.\nTap “Lock cartridge”.\nDeliver the coolant cartridge\nAt Cooling, click or tap the front coupler to dock. Use it again to refill, then seat the cartridge and close its latch.\nDeliver to Cooling\nDock with the front coupler.\nReturn to Cooling\nThe cartridge is seated. Dock again to close its latch.\nReturn to lock it\nFind the replacement dish\nLook under the relay. Pick up the dish, not the keyboard.\nCheck the equipment below the relay\nPress Space near the dish.\nReplacement dish missing\nRelease the berth. Look under the relay for the replacement dish among the loose equipment.\nExplore below the relay\nTap the dish when close.\nWrong part\nDrop the keyboard and pick up the dish under the relay.\nDitch the keyboard\nPress Q to drop the keyboard.\nRelease the berth, then drop the keyboard. Pick up the dish under Relay.\nRelease, then drop the keyboard\nTap “Drop part”.\nApproach the fill control\nFollow the marker around the rail. The control lights blue when you can use it.\nGet within reach of the fill control\nMove closer until it lights blue.\nFill the coolant cartridge\nUse the blue control to pump coolant into the cartridge.\nUse the blue fill control\nClick it or press Space.\nTap the blue control.\nFilling coolant\nWatch the coolant rise in the cartridge above the fill control.\nWait for the chamber to fill\nOpen the cargo compartment\nThe cartridge is in the forward hatch. Use the adjacent release lever.\nUse the forward release lever\nClick it or press Space within reach.\nTap it when blue.\nReleasing the cartridge\nWatch the port just below the lever. The cartridge will coast out slowly.\nWatch the open compartment\nTransferring coolant\nThe cartridge is moving through the enclosed cargo tunnel. Follow it to the forward release lever.\nFollow the tunnel to the forward lever.\nClear the Kestrel\nCross the open lane beside the ship. Hold your depth until you clear the hull.\nStrafe beside the hull\nLeave the Kestrel\nFollow the marker around the outer edge before turning toward Cooling.\nFly past the outer edge\nIsolate Power\nOpen the breaker before touching the module.\nUnlatch the module\nPull the physical release latch.\nRecover the module\nAim at the loose module, then click or tap it when in reach.\nRestore Power\nClose the breaker after the module is seated.\nAll stations restored\nCooling, Relay, and Power are ready.\nReseat the module\nFollow the socket marker.\nRelease the berth\nYou’re tethered. Release berth before moving the module.\nRelease berth to move the module.\nMove toward the socket.\n{0:0} cm offset · {1:2} m/s\nMove around the obstruction for a clear view.\nGet a clear view of the socket.\nBring the module within 6 cm.\nSteady the module to 0.20 m/s or less.\nSocket aligned\nModule aligned and steady.\nPress Space or click the latch.\nTap the socket latch.\nRelease the berth first. Follow the warning to the incoming debris.\nRelease berth before intercepting.\nClose the gap\nFollow the warning and align your path with the debris.\nAlign your path with the incoming debris.\n{0:1} m to glove · {1:2} m/s relative\nClear the path\nMove around the structure so your glove has a clear path.\nMove clear of the obstruction.\nMatch its drift\nUse short burns to bring your motion in line with the object.\nMatch the object’s drift.\nWithin reach\nYour glove can reach the debris at this drift.\nGlove within reach.\nHold G to grab.\nGlove extending\nKeep holding while your glove extends.\nKeep your grip held.\nThrust sideways away from the relay as you hold the debris.\nThrust sideways.\nGlove slipped\nRecover from the impact, then match its drift again.\nSteady the suit after impact.\nOxygen depleted\nThe suit cannot grip.\nFollow the debris trail, then match its drift.\n{0:0} cm to glove · {1:2} m/s relative\nHold “Hold to grab”.\nUse Let go to release.\nMove within 1.2 m of the coupler.\nClose to 1.2 m\nThrust opposite your drift until speed is 0.3 m/s or less.\nThrust against drift\nApproach the front of the coupler.\nUse the front\nDock at Cooling before using the coupler.\nDock at Cooling first\nThe suit is out of oxygen. This berth cannot capture it.\nNo oxygen to dock\nBring the Kestrel cartridge to this socket.\nBring the cartridge\nSeat the cartridge before locking the latch.\nSeat cartridge first\nThis berth has already refilled the suit.\nSuit already refilled\nMove until the coupler is clear of the hull.\nFind a clear approach\nMove within 1.2 m of the cartridge socket.\nApproach the front of the cartridge socket.\nDock at Cooling before using the cartridge socket.\nThe cartridge is already seated.\nCartridge already seated\nMove until the cartridge socket is clear of the hull.\nMove within 1.2 m of the latch.\nApproach the front of the latch.\nDock at Cooling before using the latch.\nThe latch is already locked.\nLatch already locked\nMove until the latch is clear of the hull.\nStay docked. Move along the front of Cooling toward the marked socket until it lights up.\nMove closer to the socket.\nUse the movement keys. Stay tethered.\nStay docked. Move along the front of Cooling toward the marked latch until it lights up.\nMove closer to the latch.\nUse the movement stick. Stay tethered.\nTurn around\nAhead\nLook right\nLook left\nLook up\nLook down\nRelease the berth before grabbing the loose module.\nRelay service incomplete\nRelease the berth and return to Relay. Power unlocks after Relay is secured.\nAim and select the module.";
i32[257] mission_copy_offsets=[
 0,1,23,44,118,133,153,178,199,292,318,346,375,390,472,503,
 529,632,651,753,775,843,945,1013,1120,1227,1269,1277,1334,1357,1381,1441,
 1467,1497,1519,1539,1559,1577,1703,1728,1820,1946,2038,2169,2300,2314,2357,2397,
 2434,2470,2490,2548,2566,2594,2675,2694,2768,2784,2805,2833,2929,2958,2994,3008,
 3068,3086,3112,3193,3240,3259,3365,3373,3395,3522,3551,3586,3610,3662,3691,3734,
 3750,3777,3802,3827,3867,3884,3942,3958,3988,4092,4110,4166,4202,4226,4253,4318,
 4337,4397,4440,4467,4537,4556,4582,4606,4632,4662,4783,4802,4831,4849,4905,4923,
 4949,5007,5043,5070,5095,5187,5211,5236,5247,5303,5322,5352,5425,5457,5478,5504,
 5584,5621,5655,5682,5739,5765,5790,5812,5828,5892,5921,5948,6019,6049,6087,6105,
 6129,6203,6230,6251,6350,6390,6408,6487,6510,6528,6599,6623,6637,6682,6701,6734,
 6753,6814,6828,6874,6896,6933,6951,6977,6995,7054,7088,7112,7141,7187,7219,7249,
 7288,7303,7330,7362,7384,7452,7487,7501,7557,7599,7638,7653,7711,7742,7758,7820,
 7848,7861,7908,7928,7944,7960,7999,8020,8080,8097,8111,8164,8194,8210,8232,8279,
 8319,8344,8367,8401,8416,8475,8496,8531,8545,8587,8609,8666,8684,8728,8748,8793,
 8814,8856,8878,8923,8945,8988,9032,9083,9116,9141,9195,9227,9260,9300,9329,9350,
 9393,9483,9510,9548,9637,9663,9702,9714,9720,9731,9741,9749,9759,9811,9836,9913,
 9940
];
i32(i32) mission_copy_length=fn(line){
 if(line<0||line>=256){0}else{
  u64 index=core.int_extend<u64>(line);mission_copy_offsets[index+1]-mission_copy_offsets[index]-1
 }
};
unit(i32) mission_copy_line=fn(line){
 i32 count=mission_copy_length(line);
 if(count>0){
  i64 start=core.int_extend<i64>(mission_copy_offsets[core.int_extend<u64>(line)]);
  i64 positive_count=core.int_extend<i64>(count);
  unsafe{bridge.mission_metric_text(mission_copy_catalog.data,core.int_trunc<u32>(positive_count),core.int_trunc<u32>(start));};
 };
};
unit() publish_copy=fn{unsafe{bridge.mission_copy(mission_copy_catalog.data,core.int_trunc<u32>(mission_copy_catalog.length));};};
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
i32 published_objective=0;
i32 published_marker=0;
i32(Query,i32,f64,bool) present=fn(q,packet,now,draw){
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
    value={.objective=next.objective;.help=next.help;.compact=if(q.power_phase==2){255}else{0};.prompt=0;.target=value.target;};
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
  i32 marker=if(q.code==2){0}else{1};
  if(draw){
   published_objective=value.objective;published_marker=marker;
   bridge.mission_text_slot(0);render_hud_line(0,1,direction,n0,n1);
   bridge.mission_text_slot(1);render_hud_line(1,value.objective,direction,n0,n1);
   bridge.mission_text_slot(2);render_hud_line(2,value.help,direction,n0,n1);
   bridge.mission_text_slot(3);render_hud_line(3,value.compact,direction,n0,n1);
   bridge.mission_text_slot(4);render_hud_line(4,value.prompt,direction,n0,n1);
  }else{
   prompt_row=[1.0,real(value.objective),real(value.help),real(value.compact),real(value.prompt),real(direction),real(marker),n0,n1];
   unsafe {bridge.mission_prompt(core.pointer_cast<*?u8>(&?prompt_row[0]),9);};
  };
  1
 }
};

unit() hide_display=fn{published_objective=0;published_marker=0;};
i32(i32) display_value=fn(lane){
 if(lane==0){published_objective}else{if(lane==1){published_marker}else{0}}
};

unit(std.utf8) metric_text=fn(text){unsafe {bridge.mission_metric_text(text.data,core.int_trunc<u32>(text.length),0);};};
i32(i32,i32,i32) prompt_recipe=fn(lane,first_length,second_length){
 if(lane==0){5}else{if(lane==1){4}else{
  if(first_length!=0&&second_length!=0){metric_text(" · ");1}else{0}
 }}
};
unit(i64) metric_int=fn(n){
 i64 ten=10;
 if(n>=ten){metric_int(n/ten);};
 i64 remainder_digit=n%ten;
 i64 ascii_digit=48+remainder_digit;
 u8[1] digit=[core.int_trunc<u8>(ascii_digit)];
 unsafe{bridge.mission_metric_text(core.pointer_cast<*?u8>(&?digit[0]),1,0);};
};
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

unit(i32,f64,f64) render_caption=fn(line,n0,n1){
 if(render_metric(line,n0,n1)==0){mission_copy_line(line);};
};
unit(i32,i32,i32,f64,f64) render_hud_line=fn(field,primary,direction,n0,n1){
 if(field==4){
  render_caption(direction,n0,n1);
  prompt_recipe(2,mission_copy_length(direction),mission_copy_length(primary));
 };
 render_caption(primary,n0,n1);
};
%%end
