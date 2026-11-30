%%start
i32(i32,f64,i32,f64) front=fn(fixture_id,fixture_depth,prop_id,prop_depth){
    if(prop_id!=0&&(fixture_id==0||prop_depth<fixture_depth)){prop_id}else{fixture_id}
};
%%end
