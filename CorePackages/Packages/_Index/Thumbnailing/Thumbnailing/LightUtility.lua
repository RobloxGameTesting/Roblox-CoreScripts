local LightUtility = {}

local Lighting = game:GetService("Lighting")

local ColorUtility = require(script.Parent.ColorUtility)
local VectorUtility = require(script.Parent.VectorUtility)

function LightUtility.AddLight(p, p2: number)
	local part = Instance.new("Part")
	part.Anchored = true
	part.Transparency = 1
	part.Shape = Enum.PartType.Ball
	part.Color = p.color
	part.Name = "ThumbnailLightAnchor_" .. tostring(p2)
	part.Parent = workspace

	local pointLight = Instance.new("PointLight")
	pointLight.Color = p.color
	pointLight.Brightness = 3
	pointLight.Range = 10
	pointLight.Shadows = true
	pointLight.Name = "PointLight_" .. tostring(p2)
	pointLight.Parent = part

	part.Position = p.worldPos
end

function LightUtility.AddLightsFromExtraParams(data, cframe: CFrame)
	local lightsFromExtraParams = false
	local pointLights = data and data.pointLights

	if pointLights then
		for i, pointLight in ipairs(pointLights) do
			local v = {
				color = ColorUtility.Color3FromString(pointLight.color),
				worldPos = cframe * VectorUtility.Vector3FromJson(pointLight.pos),
			}
			LightUtility.AddLight(v, i)
			lightsFromExtraParams = true
		end
	end

	local clockTime = data and data.clockTime
	if clockTime then
		Lighting.ClockTime = clockTime
		lightsFromExtraParams = true
	end

	local brightness = data and data.brightness
	if brightness then
		Lighting.Brightness = brightness
		lightsFromExtraParams = true
	end

	return lightsFromExtraParams
end

function LightUtility.AddDefaultPointLightRelativeTo(cframe: CFrame)
	local worldPos = cframe * Vector3.new(-5, 7, -5)
	local v = {
		color = Color3.new(1, 1, 1),
		worldPos = worldPos,
	}
	LightUtility.AddLight(v, 0)
end

function LightUtility.SetupSunlightWithJsonConfig(data)
	data = data or {
		brightness = "1",
		ambient = "124,124,124",
		colorShiftBottom = "108,94,66",
		colorShiftTop = "94,100,172",
		environmentDiffuseScale = "0",
		environmentSpecularScale = "1",
		globalShadows = "true",
		shadowSoftness = "0",
		outdoorAmbient = "0,0,0",
		clockTime = "9.5",
		geographicLatitude = "330",
		exposureCompensation = "0",
		timeOfDay = "09:30:00",
	}
	Lighting.Brightness = data.brightness and tonumber(data.brightness) or 1

	local parts = data.ambient and data.ambient:split(",") or { "124", "124", "124" }
	Lighting.Ambient = Color3.fromRGB(tonumber(parts[1]), tonumber(parts[2]), tonumber(parts[3]))

	local colorShiftBottomParts = data.colorShiftBottom and data.colorShiftBottom:split(",") or { "108", "94", "66" }
	local colorShiftTopParts = data.colorShiftTop and data.colorShiftTop:split(",") or { "94", "100", "172" }
	Lighting.ColorShift_Bottom = Color3.fromRGB(
		tonumber(colorShiftBottomParts[1]),
		tonumber(colorShiftBottomParts[2]),
		tonumber(colorShiftBottomParts[3])
	)
	Lighting.ColorShift_Top = Color3.fromRGB(
		tonumber(colorShiftTopParts[1]),
		tonumber(colorShiftTopParts[2]),
		tonumber(colorShiftTopParts[3])
	)

	Lighting.EnvironmentDiffuseScale = data.environmentDiffuseScale and tonumber(data.environmentDiffuseScale) or 0
	Lighting.EnvironmentSpecularScale = data.environmentSpecularScale and tonumber(data.environmentSpecularScale) or 1

	Lighting.GlobalShadows = data.globalShadows and data.globalShadows == "true" or false
	Lighting.ShadowSoftness = data.shadowSoftness and tonumber(data.shadowSoftness) or 0

	local outdoorAmbientParts = data.outdoorAmbient and data.outdoorAmbient:split(",") or { "0", "0", "0" }
	Lighting.OutdoorAmbient = Color3.fromRGB(
		tonumber(outdoorAmbientParts[1]),
		tonumber(outdoorAmbientParts[2]),
		tonumber(outdoorAmbientParts[3])
	)
	Lighting.ClockTime = data.clockTime and tonumber(data.clockTime) or 9.5
	Lighting.GeographicLatitude = data.geographicLatitude and tonumber(data.geographicLatitude) or 330
	Lighting.ExposureCompensation = data.exposureCompensation and tonumber(data.exposureCompensation) or 0
	Lighting.TimeOfDay = data.timeOfDay or "09:30:00"
end

function LightUtility.SetupSceneLight(light, name: string?)
	light = light or {}
	local lightType = light.lightType or "SpotLight"
	name = name or lightType
	local part = Instance.new("Part")
	part.Anchored = true
	part.Transparency = 1
	part.Size = light.partSize or Vector3.new(4, 1, 2)
	part.Shape = light.partType or Enum.PartType.Block
	part.Name = "ThumbnailLightAnchor_" .. tostring(name)
	part.Parent = workspace

	local instance = Instance.new(lightType)
	instance.Enabled = light.enabled == nil or light.enabled
	instance.Color = light.color or Color3.fromRGB(255, 255, 255)
	instance.Brightness = light.brightness or 10
	instance.Range = light.range or 12
	instance.Angle = light.angle or 30
	instance.Shadows = light.shadows == nil or light.shadows
	instance.Name = tostring(name)
	instance.Parent = part

	part.CFrame = light.partCFrame
end

function LightUtility.SetupSpotLight(light, name: string?)
	light = light or {}
	light.lightType = "SpotLight"
	LightUtility.SetupSceneLight(light, name)
end

function LightUtility.SetupSpotLightsIn3PointLighting(p)
	p = p or {
		keyLight = {
			partCFrame = CFrame.new(2.219, 103.178, 4.675) * CFrame.Angles(30, 60, -90),
			color = Color3.fromRGB(218, 196, 144),
			brightness = 11.2,
			range = 12,
			angle = 54,
		},
		fillLight = {
			partCFrame = CFrame.new(3.554, 107.01, -1.036) * CFrame.Angles(-15, 90, -90),
			color = Color3.fromRGB(255, 255, 255),
			brightness = 1.6,
			range = 12,
			angle = 36,
		},
	}
	if p.keyLight then
		LightUtility.SetupSpotLight(p.keyLight, "KeyLight")
	end
	if p.fillLight then
		LightUtility.SetupSpotLight(p.fillLight, "FillLight")
	end
end

function LightUtility.SetupSpotLightsIn3PointLightingWithJsonConfig(data)
	data = data or {
		rotation = "105",
		keyCFrame = "2.219,103.178,4.675,30,60,-90",
		keyBrightness = "11.2",
		keyRange = "12",
		keyAngle = "54",
		keyColor = "218,196,144",
		fillCFrame = "3.554,107.01,-1.036,-15,90,-90",
		fillBrightness = "1.6",
		fillRange = "12",
		fillAngle = "36",
		fillColor = "255,255,255",
	}
	local rotation = data.rotation and tonumber(data.rotation) or 105
	local cframe = CFrame.Angles(0, math.rad(rotation), 0)

	local parts = data.keyCFrame and data.keyCFrame:split(",") or { "2.219", "103.178", "4.675", "30", "60", "-90" }
	local partCFrame = cframe:ToWorldSpace(
		CFrame.new(
			tonumber(parts[1]) or 0,
			tonumber(parts[2]) or 0,
			tonumber(parts[3]) or 0
		) * CFrame.Angles(
			math.rad(tonumber(parts[4]) or 0),
			math.rad(tonumber(parts[5]) or 0),
			math.rad(tonumber(parts[6]) or 0)
		)
	)

	local fillCFrameParts = data.fillCFrame and data.fillCFrame:split(",") or {
		"3.554", "107.01", "-1.036", "-15", "90", "-90",
	}
	local cframePartCFrame = cframe:ToWorldSpace(
		CFrame.new(
			tonumber(fillCFrameParts[1]) or 0,
			tonumber(fillCFrameParts[2]) or 0,
			tonumber(fillCFrameParts[3]) or 0
		) * CFrame.Angles(
			math.rad(tonumber(fillCFrameParts[4]) or 0),
			math.rad(tonumber(fillCFrameParts[5]) or 0),
			math.rad(tonumber(fillCFrameParts[6]) or 0)
		)
	)

	local keyBrightness = data.keyBrightness and tonumber(data.keyBrightness) or 11.2
	local keyRange = data.keyRange and tonumber(data.keyRange) or 12
	local keyAngle = data.keyAngle and tonumber(data.keyAngle) or 54
	local keyColorParts = data.keyColor and data.keyColor:split(",") or { "218", "196", "144" }

	local fillBrightness = data.fillBrightness and tonumber(data.fillBrightness) or 1.6
	local fillRange = data.fillRange and tonumber(data.fillRange) or 12
	local fillAngle = data.fillAngle and tonumber(data.fillAngle) or 36
	local fillColorParts = data.fillColor and data.fillColor:split(",") or { "255", "255", "255" }

	LightUtility.SetupSpotLightsIn3PointLighting({
		keyLight = {
			partCFrame = partCFrame,
			color = Color3.fromRGB(tonumber(keyColorParts[1]), tonumber(keyColorParts[2]), tonumber(keyColorParts[3])),
			brightness = keyBrightness,
			range = keyRange,
			angle = keyAngle,
		},
		fillLight = {
			partCFrame = cframePartCFrame,
			color = Color3.fromRGB(
				tonumber(fillColorParts[1]),
				tonumber(fillColorParts[2]),
				tonumber(fillColorParts[3])
			),
			brightness = fillBrightness,
			range = fillRange,
			angle = fillAngle,
		},
	})
end

return LightUtility