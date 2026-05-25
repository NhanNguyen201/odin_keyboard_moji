#version 330

in vec2 fragTexCoord;
in vec4 fragColor;

out vec4 finalColor;

uniform sampler2D texture0;

uniform vec2 screenSize;
uniform float uTime;

const vec2 d = vec2(0.0, 1.0);

float rand(float n){return fract(sin(n) * 43758.5453123);}
float rand(vec2 n) { 
	return fract(sin(dot(n, vec2(12.9898, 4.1414))) * 43758.5453);
}

float noise(vec2 p){
	vec2 ip = floor(p);
	vec2 u = fract(p);
	u = u*u*(3.0-2.0*u);
	
	float res = mix(
		mix(rand(ip),rand(ip+vec2(1.0,0.0)),u.x),
		mix(rand(ip+vec2(0.0,1.0)),rand(ip+vec2(1.0,1.0)),u.x),u.y);
	return res*res;
}

void main() {


    vec4 texel = texture(texture0, fragTexCoord);

    vec2 pixelPos = fragTexCoord * screenSize;

    float get_noise = noise(vec2(pixelPos.x * 0.013 + uTime * .15, pixelPos.y * 0.011 - uTime * .55) );
  
    vec3 distorted = vec3(
        texel.r * (1. - (abs(sin(get_noise * 1.5) ) * .55)),
        texel.g * (1. - (abs(sin(get_noise * 1.8) ) * .55)),
        texel.b * (1. - (abs(sin(get_noise * 2.6) ) * .45))
    );
    vec3 step_vec = distorted.rgb;
    // step_vec.r *= .55;
    // step_vec.b *= .33;
    vec4 outsideColor = mix(
        vec4(distorted, 0.55),
        vec4(texel.rgb , 0.55), 
        step(0.15,  1.- length(step_vec ))
    );

    finalColor = outsideColor;
}