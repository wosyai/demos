%%start
f64(i32,i32) field=fn(selected,lane){
 if(lane==0){0.0002}
 else{if(lane==4){if(selected==2||selected==3){core.sint_to_float<f64>(selected-1)}else{0.0}}
 else{if(selected==1){if(lane==1){0.0}else{0.34}}
 else{if(selected<=3){0.6205}
 else{if(selected==4){0.62}
 else{if(selected==5){if(lane==1){0.62}else{0.61}}
 else{if(lane==1){0.62}else{if(lane==2){0.34}else{0.71}}}}}}}}
};
%%end
