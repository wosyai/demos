%%start
struct Packet { i32 value; }
unit(*!Packet) write_packet = fn(packet) { (*packet).value = 5; };
i32(*Packet) read_packet = fn(packet) { (*packet).value };
i32(*!Packet, i32) edit = fn(packet, choose) {
 if(choose > 0) { write_packet(&!(*packet)); };
 read_packet(&(*packet))
};
i32() observed_result = fn {
 Packet first = { .value = 3; };
 Packet second = { .value = 3; };
 edit(&!first, 1) * 10 + edit(&!second, 0)
};
%%end
