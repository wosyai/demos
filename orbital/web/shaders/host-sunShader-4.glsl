
const vec3 sunDir={{orbital:0}};
vec3 lightClip(vec3 p){
 vec3 q=p-{{orbital:1}};
 return vec3(dot(q,{{orbital:2}})/{{orbital:3}},
             dot(q,{{orbital:4}})/{{orbital:5}},
            -dot(q,sunDir)/{{orbital:6}});
}

