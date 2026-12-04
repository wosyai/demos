%%start
struct Packet { i32 value; }
Packet first = { .value = 3; };
Packet second = { .value = 5; };
i32(*Packet) read_packet = fn(packet) { (*packet).value };
*Packet(i32) selected = fn(selector) {
 if(selector == 0) { &first } else { &second }
};
i32() observed_result = fn {
 first = { .value = 7; };
 read_packet(&first) * 10 + read_packet(selected(1))
};
%%end
