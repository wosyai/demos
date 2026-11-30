%%start
std=namespace std "bootstrap.w";
fixture=extern wasm "literal_fixture" {unsafe unit(*?u8,u32) text;};
unit() literal_packet=fn{
    std.utf8 sample="Reparação 🛰𐍈";
    unsafe{fixture.text(sample.data,core.int_trunc<u32>(sample.length));};
};
%%end
