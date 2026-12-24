%%start
struct copy Bias { f64 factor; f64 units; }
Bias(bool) for_detail=fn(detailed){
 if(detailed){{.factor=1.1;.units=1.3;}}else{{.factor=1.25;.units=1.8;}}
};
%%end
