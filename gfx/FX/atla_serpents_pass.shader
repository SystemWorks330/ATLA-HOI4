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
	float vOriginalX : TEXCOORD1;
};

VertexShader = {
	MainCode PassVertex
	[[
		VS_OUTPUT main( const VS_INPUT v )
		{
			VS_OUTPUT result;
			float4 pos = mul( WorldViewProjectionMatrix, float4( v.vPosition.xyz, 1.0 ) );
			result.vTexCoord = v.vTexCoord;
			result.vOriginalX = 0.5 + 0.5 * pos.x / pos.w;
			pos.x += pos.w * v.vTexCoord.x;
			result.vPosition = pos;
			return result;
		}
	]]
}

PixelShader = {
	MainCode PassPixel
	[[
		float4 main( VS_OUTPUT v ) : PDX_COLOR
		{
			const float cardWidth = 281.0;
			const float cardLeft = 289.0;
			const float slotWidth = 40.0;
			float screenWidth = cardWidth * ddx( v.vTexCoord.x ) / ddx( v.vOriginalX );
			float origin = v.vOriginalX * screenWidth - v.vTexCoord.x * cardWidth;
			float slots = clamp( floor( ( cardLeft - origin ) / slotWidth + 0.5 ), 0.0, 6.0 );
			float x = v.vTexCoord.x * ( cardWidth + 0.5 * screenWidth ) - slots * slotWidth;
			const float leftBias = 0.02;
			const float rightBias = 0.08;
			if ( x < leftBias || x >= cardWidth + rightBias )
				return float4( 0.0, 0.0, 0.0, 0.0 );
			return tex2D( MapTexture, float2( x / cardWidth, v.vTexCoord.y ) ) * Color;
		}
	]]
}

BlendState BlendState
{
	BlendEnable = yes
	SourceBlend = "src_alpha"
	DestBlend = "inv_src_alpha"
}

Effect Up      { VertexShader = "PassVertex" PixelShader = "PassPixel" }
Effect Down    { VertexShader = "PassVertex" PixelShader = "PassPixel" }
Effect Disable { VertexShader = "PassVertex" PixelShader = "PassPixel" }
Effect Over    { VertexShader = "PassVertex" PixelShader = "PassPixel" }
