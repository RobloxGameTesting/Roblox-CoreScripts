local Style = script:FindFirstAncestor("Style")
local parent = Style.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local ColorMode = Foundation.Enums.ColorMode
local getSceneOverridesStore = require(script.Parent.getSceneOverridesStore)

local function SceneOverridesRegistry(p)
	local isActive = p.isActive
	local tokens = useTokens()

	local sceneOverrides = React.useMemo(function()
		local color3 = tokens.Color.Extended.Gray.Gray_300.Color3
		local gray400Color3 = tokens.Color.Extended.Gray.Gray_400.Color3
		local gray500Color3 = tokens.Color.Extended.Gray.Gray_500.Color3
		local gray700Color3 = tokens.Color.Extended.Gray.Gray_700.Color3
		local gray800Color3 = tokens.Color.Extended.Gray.Gray_800.Color3
		local gray900Color3 = tokens.Color.Extended.Gray.Gray_900.Color3
		local gray1100Color3 = tokens.Color.Extended.Gray.Gray_1100.Color3

		local surface200Color3 = tokens.Color.Surface.Surface_200.Color3
		local surface100Color3 = tokens.Color.Surface.Surface_100.Color3

		local name = tokens.Config.ColorMode.Name
		if name == ColorMode.Light then
			return {
				SkyboxBlockerColor = gray400Color3:Lerp(surface200Color3, 0.6),
				SkyboxBlockerTransparency = 0,
				BackPanel = gray500Color3:Lerp(surface200Color3, 0.6),
				Clouds = gray500Color3:Lerp(surface200Color3, 0.3),
				LargerShapes = gray500Color3:Lerp(surface200Color3, 0.4),
				AvatarParticles = gray500Color3:Lerp(surface200Color3, 0.4),
				Baseplate = color3:Lerp(surface200Color3, 0.2),
				FogColor = gray400Color3:Lerp(surface200Color3, 0.4),
				FogStart = 400,
				FogEnd = 500,
			}
		end
		return {
			SkyboxBlockerColor = gray800Color3:Lerp(surface200Color3, 0.3),
			SkyboxBlockerTransparency = 0,
			BackPanel = gray700Color3:Lerp(surface200Color3, 0.3),
			Clouds = gray700Color3:Lerp(surface200Color3, 0.3),
			LargerShapes = gray700Color3:Lerp(surface100Color3, 0.4),
			AvatarParticles = gray700Color3:Lerp(surface200Color3, 0.4),
			Baseplate = gray900Color3:Lerp(surface200Color3, 0.2),
			FogColor = gray1100Color3:Lerp(surface200Color3, 0.3),
			FogStart = 400,
			FogEnd = 500,
		}
	end, { tokens })

	React.useEffect(function()
		local sceneOverridesStore = getSceneOverridesStore()
		if not isActive then
			return
		end

		sceneOverridesStore.setSceneOverrides(sceneOverrides)
		return function()
			sceneOverridesStore.setSceneOverrides(nil)
		end
	end, { isActive, sceneOverrides })

	return p.children
end

return SceneOverridesRegistry