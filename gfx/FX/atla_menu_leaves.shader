Includes = { "buttonstate.fxh" }

PixelShader = {
	Samplers = {
		MapTexture = {
			Index = 0
			MagFilter = "Linear"
			MinFilter = "Linear"
			MipFilter = "None"
			AddressU = "Clamp"
			AddressV = "Clamp"
		}
	}
}

VertexStruct VS_OUTPUT
{
	float4 vPosition : PDX_POSITION;
	float2 vTexCoord : TEXCOORD0;
};

VertexShader = {
	MainCode MenuVertex
	[[
		VS_OUTPUT main( const VS_INPUT v )
		{
			VS_OUTPUT result;
			result.vPosition = mul( WorldViewProjectionMatrix, float4( v.vPosition.xyz, 1.0 ) );
			result.vTexCoord = v.vTexCoord + Offset;
			return result;
		}
	]]
}

PixelShader = {
	Code
	[[
		float4 Leaves( float4 scene, float2 uv, float2 grid, float depth )
		{
			float2 cell = uv * grid;
			cell.x += Time * ( 0.044 + 0.047 * depth );
			float lane = frac( floor( cell.x ) * 0.618 + 0.33 * depth );
			cell.y += lane * 4.7 - Time * ( 0.115 + 0.051 * depth + 0.063 * lane );
			float seed = frac( dot( floor( cell ), float2( 0.349, 0.723 ) ) + depth * 0.53 );
			float2 p = ( frac( cell ) - 0.5 ) * ( float2( 1920.0, 1440.0 ) / grid );
			p.y += ( frac( seed * 13.7 ) - 0.5 ) * 170.0;
			if ( abs( p.y ) > 34.0 )
				return scene;

			float phase = Time * ( 0.92 + 0.43 * seed ) + seed * 23.0;
			float sway = sin( phase );
			p.x += ( frac( seed * 5.1 ) - 0.5 ) * 68.0 + sway * ( 23.0 + 20.0 * depth );
			p.y += sin( phase * 2.0 ) * 10.0;
			float radius = ( 6.0 + 5.8 * depth ) * ( 0.77 + 0.47 * frac( seed * 7.3 ) );
			if ( max( abs( p.x ), abs( p.y ) ) > 1.38 * radius + 1.0 )
				return scene;

			float angle = 0.36 + 0.86 * sway + seed * 3.14;
			float2 axis = float2( cos( angle ), sin( angle ) );
			float x = dot( p, axis ) / radius;
			float y = dot( p, float2( -axis.y, axis.x ) );
			float roll = sin( phase * 1.63 );
			float curve = ( 1.0 - x * x ) * radius;
			y -= 0.15 * roll * curve;
			float blade = curve * ( 0.17 + 0.32 * abs( roll ) ) * ( 1.0 - 0.33 * x ) - abs( y );
			float stem = min( 0.46 - abs( y ), min( x + 1.32, -x - 0.75 ) * radius );
			float coverage = saturate( 0.5 + 0.76 * max( blade, stem ) );
			float hue = frac( seed * 11.2 );
			float3 ink = lerp( float3( 0.69, 0.18, 0.065 ), float3( 1.0, 0.68, 0.17 ), hue );
			ink = lerp( ink, float3( 0.54, 0.48, 0.15 ), saturate( 9.0 * hue - 7.7 ) );
			ink *= 0.81 + 0.32 * saturate( 0.5 + y * roll );
			ink += float3( 0.23, 0.18, 0.06 ) * saturate( 0.8 - abs( y ) );
			return lerp( scene, float4( ink, 1.0 ), coverage * ( 0.58 + 0.31 * depth ) );
		}
	]]

	MainCode MenuPixel
	[[
		float4 main( VS_OUTPUT v ) : PDX_COLOR
		{
			float4 layer = tex2D( MapTexture, v.vTexCoord );
			layer = Leaves( layer, v.vTexCoord, float2( 9.0, 4.0 ), 0.0 );
			layer = Leaves( layer, v.vTexCoord, float2( 7.0, 3.0 ), 1.0 );
			return float4( layer.rgb * Color.rgb, layer.a ) * Color.a;
		}
	]]
}

BlendState BlendState
{
	BlendEnable = yes
	SourceBlend = "ONE"
	DestBlend = "inv_src_alpha"
}

Effect Up      { VertexShader = "MenuVertex" PixelShader = "MenuPixel" }
Effect Down    { VertexShader = "MenuVertex" PixelShader = "MenuPixel" }
Effect Disable { VertexShader = "MenuVertex" PixelShader = "MenuPixel" }
Effect Over    { VertexShader = "MenuVertex" PixelShader = "MenuPixel" }
