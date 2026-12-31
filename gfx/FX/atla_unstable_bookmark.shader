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
	MainCode BookmarkVertex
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
	MainCode BookmarkPixel
	[[
		float4 main( VS_OUTPUT v ) : PDX_COLOR
		{
			float4 art = tex2D( MapTexture, v.vTexCoord );
			float grey = 0.065 + 0.60 * dot( art.rgb, float3( 0.2126, 0.7152, 0.0722 ) );
			float distanceY = abs( v.vTexCoord.y - 0.5 ) * 104.0;
			float opacity = smoothstep( 11.0, 14.0, distanceY );
			float x = v.vTexCoord.x * 180.0;
			if ( x < 12.0 || x >= 165.0 )
			{
				grey *= opacity;
				opacity = 1.0;
			}
			return float4( grey, grey, grey, art.a * opacity ) * Color;
		}
	]]
}

BlendState BlendState
{
	BlendEnable = yes
	SourceBlend = "src_alpha"
	DestBlend = "inv_src_alpha"
}

Effect Up      { VertexShader = "BookmarkVertex" PixelShader = "BookmarkPixel" }
Effect Down    { VertexShader = "BookmarkVertex" PixelShader = "BookmarkPixel" }
Effect Disable { VertexShader = "BookmarkVertex" PixelShader = "BookmarkPixel" }
Effect Over    { VertexShader = "BookmarkVertex" PixelShader = "BookmarkPixel" }
