Includes = {
}

PixelShader =
{
	Samplers =
	{
		TextureOne =
		{
			Index = 0
			MagFilter = "Point"
			MinFilter = "Point"
			MipFilter = "None"
			AddressU = "Wrap"
			AddressV = "Wrap"
		}
		TextureTwo =
		{
			Index = 1
			MagFilter = "Point"
			MinFilter = "Point"
			MipFilter = "None"
			AddressU = "Wrap"
			AddressV = "Wrap"
		}
	}
}


VertexStruct VS_INPUT
{
    float4 vPosition  : POSITION;
    float2 vTexCoord  : TEXCOORD0;
};

VertexStruct VS_OUTPUT
{
    float4  vPosition : PDX_POSITION;
    float2  vTexCoord0 : TEXCOORD0;
};


ConstantBuffer( 0, 0 )
{
	float4x4 WorldViewProjectionMatrix; 
	float4 vFirstColor;
	float4 vSecondColor;
	float CurrentState;
};


VertexShader =
{
	MainCode VertexShader
	[[
		
		VS_OUTPUT main(const VS_INPUT v )
		{
			VS_OUTPUT Out;
		   	Out.vPosition  = mul( WorldViewProjectionMatrix, v.vPosition );
			Out.vTexCoord0  = v.vTexCoord;
			Out.vTexCoord0.y = abs( Out.vTexCoord0.y );
		
			return Out;
		}
		
	]]
}

PixelShader =
{
	MainCode PixelColor
	[[
		
		float4 main( VS_OUTPUT v ) : PDX_COLOR
		{
			float delta = ( CurrentState - 0.5f ) * 200.0f;
			float targetY = 100.0f - delta * v.vTexCoord0.x;
			float pixelY = v.vTexCoord0.y * 200.0f;
			float slope = delta / 10.0f;
			float distance = abs( pixelY - targetY ) / sqrt( 1.0f + slope * slope );
			float alpha = 1.0f - smoothstep( 0.65f, 1.35f, distance );
			return float4( 0.85f, 0.12f, 0.08f, alpha );
		}
		
	]]

	MainCode PixelTexture
	[[
		
		float4 main( VS_OUTPUT v ) : PDX_COLOR
		{
			float delta = ( CurrentState - 0.5f ) * 200.0f;
			float targetY = 100.0f - delta * v.vTexCoord0.x;
			float pixelY = v.vTexCoord0.y * 200.0f;
			float slope = delta / 10.0f;
			float distance = abs( pixelY - targetY ) / sqrt( 1.0f + slope * slope );
			float alpha = 1.0f - smoothstep( 0.65f, 1.35f, distance );
			return float4( 0.85f, 0.12f, 0.08f, alpha );
		}
		
	]]
}


BlendState BlendState
{
	BlendEnable = yes
	SourceBlend = "SRC_ALPHA"
	DestBlend = "INV_SRC_ALPHA"
}


Effect Color
{
	VertexShader = "VertexShader"
	PixelShader = "PixelColor"
}

Effect Texture
{
	VertexShader = "VertexShader"
	PixelShader = "PixelTexture"
}

