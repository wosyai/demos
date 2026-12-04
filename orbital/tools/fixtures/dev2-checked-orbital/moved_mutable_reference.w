%%start
struct Packet { i32 value; }
unit(*!Packet) write_packet = fn(packet) { (*packet).value = 5; };
i32(*Packet) read_packet = fn(packet) { (*packet).value };
i32(*!Packet) invalid = fn(packet) {
 write_packet(packet);
 read_packet(&(*packet))
};
i32() observed_result = fn {
 Packet owner = { .value = 3; };
 invalid(&!owner)
};
%%end
