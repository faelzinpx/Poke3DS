shader_type spatial;
#include "mar_comum.gdshaderinc"
void fragment(){
 ALBEDO=distant_color(UV,COLOR,NORMAL,VIEW);
 ROUGHNESS=.32;
 SPECULAR=.26;
}
