local VrSpatialUi = script:FindFirstAncestor("VrSpatialUi")
local parent = VrSpatialUi.Parent
local InExperienceUIVRIXP = require(parent.SharedExperimentDefinition).InExperienceUIVRIXP
local isInExperienceUIVREnabled = require(parent.SharedExperimentDefinition).isInExperienceUIVREnabled
local LuauPolyfill
if isInExperienceUIVREnabled then
	LuauPolyfill = require(parent.LuauPolyfill)
end
local vector2 = Vector2.new(0, 0)
local cframe = CFrame.new(0, 0, 0)

local defineFastInt = game:DefineFastInt("SpatialUIResolutionScale", 100)
local v = defineFastInt / 100
local defineFastInt2 = game:DefineFastInt("SpatialUIPanelDragBarDistance", 10)
local defineFastInt3 = game:DefineFastInt("SpatialUIPanelZOffset", 100)
local SharedFlags = require(parent.SharedFlags)
local FFlagEnableInExperienceUIPCVRFix = SharedFlags.FFlagEnableInExperienceUIPCVRFix
local FFlagSpatialUIRobloxGuiPanelTransparent = SharedFlags.FFlagSpatialUIRobloxGuiPanelTransparent

local defineFastInt4 = game:DefineFastInt("SpatialUIChromeSubMenuHeight", 448)

local spatialUIType = {
	ScreenUI = "ScreenUI",
	SpatialUI = "SpatialUI",
	SpatialUIPartOnly = "SpatialUIPartOnly",
	SpatialUIRoact = "SpatialUIRoact",
}

local panelType = {
	Chat = "Chat",
	RobloxGui = "RobloxGui",
	BottomBar = "BottomBar",
	MoreMenu = "MoreMenu",
	ChromeSubMenu = "ChromeSubMenu",
	ToolTipsContainer = "ToolTipsContainer",
}

local spatialUIGroupType = {
	MainUIGroup = "MainUIGroup",
	MenuUIGroup = "MenuUIGroup",
	ChatUIGroup = "ChatUIGroup",
	ChromeSubMenuUIGroup = "ChromeSubMenuUIGroup",
	WristUIGroup = "WristUIGroup",
}

local v2 = 800 / v

local function pixelToScaledSize(x: number) -- 7 equivalent calls inferred from this helper
	return x / v2
end

local function getScaledResolutionForPart(p: number, defineFastInt: number): Vector2 -- 6 equivalent calls inferred from this helper
	return Vector2.new(pixelToScaledSize(p), pixelToScaledSize(defineFastInt)) -- inferred equivalent call
end

local function panelDistanceWithSpacing(vector: Vector2, vector_2: Vector2, p: number): Vector2 -- 4 equivalent calls inferred from this helper
	local result = pixelToScaledSize(p) -- inferred equivalent call
	local x = vector.X * 0.5 + vector_2.X * 0.5 + result
	local y = vector.Y * 0.5 + vector_2.Y * 0.5 + result
	return Vector2.new(x, y)
end

local function alignPanelLeftToAnchor(partSize: Vector2, partSize2: Vector2): number -- 1 equivalent call inferred from this helper
	return partSize2.X * 0.5 - partSize.X * 0.5
end

local function alignPanelTopToAnchor(partSize: Vector2, partSize2: Vector2): number -- 2 equivalent calls inferred from this helper
	return partSize.Y * 0.5 - partSize2.Y * 0.5
end

local function alignPanelBottomToAnchor(partSize: Vector2, partSize2: Vector2): number -- 2 equivalent calls inferred from this helper
	return partSize2.Y * 0.5 - partSize.Y * 0.5
end

local function getAdditionalZOffsetIfNeeded() -- 4 equivalent calls inferred from this helper
	if InExperienceUIVRIXP:isMovePanelToCenter() then
		return defineFastInt3 / 1000
	end

	return 0
end

local v3 = {
	PANEL_TO_PANEL = 10,
	PANEL_TO_BOTTOMBAR = 10,
	PANEL_TO_DRAGBAR = defineFastInt2,
	PANEL_TO_CHROME_BOTTOM_OFFSET = 24,
}

local function getPanelAroundLeftOrRightEdgeRotation(partSize: Vector2, degrees: number): CFrame
	local x = partSize.X * 0.5 + pixelToScaledSize(v3.PANEL_TO_PANEL) * 0.5 -- inferred equivalent call

	local vector3 = if degrees > 0 then Vector3.new(x, 0, 0) else Vector3.new(-1 * x, 0, 0)

	local cframe = CFrame.new(vector3)
	local cframe2 = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(degrees))
	local cframe3 = CFrame.new(-vector3)
	return cframe * cframe2 * cframe3
end

local partSize
if isInExperienceUIVREnabled then
	partSize = getScaledResolutionForPart(943, 640) -- inferred equivalent call
else
	partSize = Vector2.new(0.532, 0.3395) * (10 / 3)
end

local partSize2
if isInExperienceUIVREnabled then
	partSize2 = getScaledResolutionForPart(434, 264) -- inferred equivalent call
else
	partSize2 = Vector2.new(0.1365, 0.1995) * (10 / 3)
end

local partSize3
if isInExperienceUIVREnabled then
	partSize3 = getScaledResolutionForPart(800, 640) -- inferred equivalent call
else
	partSize3 = Vector2.new(0.532, 0.3395) * (10 / 3)
end

local partSize4
if isInExperienceUIVREnabled then
	partSize4 = getScaledResolutionForPart(317, if FFlagEnableInExperienceUIPCVRFix then defineFastInt4 else 292) -- inferred equivalent call
else
	partSize4 = vector2
end

local vector = if isInExperienceUIVREnabled then getScaledResolutionForPart(943, 64) else vector2 -- inferred equivalent call
local partSize5 = if isInExperienceUIVREnabled then Vector2.new(vector.X, pixelToScaledSize(120)) else vector2 -- inferred equivalent call
local vector_2 = if isInExperienceUIVREnabled then getScaledResolutionForPart(296, 40) else vector2 -- inferred equivalent call
local v4

if isInExperienceUIVREnabled then
	v4 = {
		[spatialUIGroupType.MenuUIGroup] = getPanelAroundLeftOrRightEdgeRotation(
			partSize3,
			if InExperienceUIVRIXP:isMovePanelToCenter() then 0 else 15
		),
		[spatialUIGroupType.ChatUIGroup] = getPanelAroundLeftOrRightEdgeRotation(
			partSize2,
			if InExperienceUIVRIXP:isMovePanelToCenter() then 0 else -15
		),
	}
else
	v4 = {}
end

local cframe2
if isInExperienceUIVREnabled then
	cframe2 = CFrame.new(
		if InExperienceUIVRIXP:isMovePanelToCenter() then 0 else -1 * panelDistanceWithSpacing( -- inferred equivalent call
			partSize,
			partSize3,
			v3.PANEL_TO_PANEL
		).X,
		alignPanelTopToAnchor(partSize, partSize3), -- inferred equivalent call
		getAdditionalZOffsetIfNeeded() -- inferred equivalent call
	) * v4[spatialUIGroupType.MenuUIGroup]
else
	cframe2 = CFrame.new(0.4, -0.36, 0) * CFrame.Angles(0, math.pi, 0)
end

local cframe3
if isInExperienceUIVREnabled then
	cframe3 = CFrame.new(
		if InExperienceUIVRIXP:isMovePanelToCenter() then alignPanelLeftToAnchor(partSize, partSize2) else panelDistanceWithSpacing( -- inferred equivalent call
			partSize,
			partSize2,
			v3.PANEL_TO_PANEL
		).X,
		alignPanelTopToAnchor(partSize, partSize2), -- inferred equivalent call
		getAdditionalZOffsetIfNeeded() -- inferred equivalent call
	) * v4[spatialUIGroupType.ChatUIGroup]
else
	cframe3 = CFrame.new(
		partSize.X * 0.5 + partSize2.X * 0.5 + 1 / 15,
		(partSize.Y - partSize2.Y) / 2,
		0
	)
end

local uiGroupElementOffset
if isInExperienceUIVREnabled then
	uiGroupElementOffset = CFrame.new(
		0,
		alignPanelBottomToAnchor(partSize, partSize4) + pixelToScaledSize(v3.PANEL_TO_CHROME_BOTTOM_OFFSET), -- inferred equivalent call
		getAdditionalZOffsetIfNeeded() -- inferred equivalent call
	) * CFrame.Angles(0, math.pi, 0)
else
	uiGroupElementOffset = cframe
end

local uiGroupElementOffset2
if isInExperienceUIVREnabled then
	uiGroupElementOffset2 = CFrame.new(
		0,
		alignPanelBottomToAnchor(partSize, partSize5) - pixelToScaledSize(v3.PANEL_TO_BOTTOMBAR), -- inferred equivalent call
		getAdditionalZOffsetIfNeeded() -- inferred equivalent call
	) * CFrame.Angles(0, math.pi, 0)
else
	uiGroupElementOffset2 = cframe
end

local v5 = {
	[panelType.Chat] = {
		type = spatialUIType.SpatialUI,
		spatialPanelProps = {
			name = "ExperienceChat",
			faceCamera = true,
			lerp = true,
			partSize = partSize2,
			virtualScreenSize = partSize2 * v2,
		},
	},
	[panelType.RobloxGui] = {
		type = spatialUIType.SpatialUIPartOnly,
		spatialPanelProps = {
			name = "RobloxGuiPanel-PartOnly",
			faceCamera = true,
			lerp = true,
			partSize = partSize,
			transparency = if FFlagSpatialUIRobloxGuiPanelTransparent then 1 else 0.5,
		},
	},
}
if isInExperienceUIVREnabled then
	v5 = LuauPolyfill.Object.assign(v5, {
		[panelType.MoreMenu] = {
			type = spatialUIType.SpatialUI,
			spatialPanelProps = {
				name = "MoreMenu",
				faceCamera = true,
				lerp = true,
				partSize = partSize3,
				virtualScreenSize = partSize3 * v2,
			},
		},
		[panelType.ChromeSubMenu] = {
			type = spatialUIType.SpatialUI,
			spatialPanelProps = {
				name = "ChromeSubMenu",
				faceCamera = true,
				lerp = true,
				partSize = partSize4,
				virtualScreenSize = partSize4 * v2,
			},
		},
		[panelType.ToolTipsContainer] = {
			type = spatialUIType.SpatialUI,
			spatialPanelProps = {
				name = "ToolTipsContainer",
				faceCamera = true,
				lerp = true,
				partSize = partSize5,
				virtualScreenSize = partSize5 * v2,
			},
		},
	})
end

local v6 = {
	[panelType.Chat] = {
		uiGroup = if isInExperienceUIVREnabled then spatialUIGroupType.ChatUIGroup else spatialUIGroupType.MainUIGroup,
		cameraFixedPanelProp = { uiGroupElementOffset = cframe3 },
	},
	[panelType.RobloxGui] = {
		uiGroup = spatialUIGroupType.MainUIGroup,
		cameraFixedPanelProp = { uiGroupElementOffset = CFrame.new(0, 0, 0) },
	},
}

if isInExperienceUIVREnabled then
	v6 = LuauPolyfill.Object.assign(v6, {
		[panelType.MoreMenu] = {
			uiGroup = spatialUIGroupType.MenuUIGroup,
			cameraFixedPanelProp = { uiGroupElementOffset = cframe2 },
		},
		[panelType.ChromeSubMenu] = {
			uiGroup = spatialUIGroupType.ChromeSubMenuUIGroup,
			cameraFixedPanelProp = { uiGroupElementOffset = uiGroupElementOffset },
		},
		[panelType.ToolTipsContainer] = {
			uiGroup = spatialUIGroupType.MainUIGroup,
			cameraFixedPanelProp = { uiGroupElementOffset = uiGroupElementOffset2 },
		},
	})
end

local cframe4
if isInExperienceUIVREnabled then
	cframe4 = CFrame.new(
		0,
		-1 * panelDistanceWithSpacing(partSize, vector, v3.PANEL_TO_BOTTOMBAR).Y, -- inferred equivalent call
		0
	) * CFrame.Angles(0, math.pi, 0)
else
	cframe4 = CFrame.new(0, -partSize.Y * 0.5 - 0.075 - 1 / 30, 0) * CFrame.Angles(0, math.pi, 0)
end

local v7 = {
	[panelType.BottomBar] = spatialUIGroupType.MainUIGroup,
	[panelType.MoreMenu] =
		if isInExperienceUIVREnabled then spatialUIGroupType.MenuUIGroup else spatialUIGroupType.MainUIGroup,
}
if isInExperienceUIVREnabled then
	v7 = LuauPolyfill.Object.assign(v7, {
		[panelType.Chat] = spatialUIGroupType.ChatUIGroup,
		[panelType.ChromeSubMenu] = spatialUIGroupType.ChromeSubMenuUIGroup,
		[panelType.ToolTipsContainer] = spatialUIGroupType.MainUIGroup,
	})
end

local v8 = {
	[panelType.BottomBar] = cframe4,
	[panelType.MoreMenu] = cframe2,
}

if isInExperienceUIVREnabled then
	v8 = LuauPolyfill.Object.assign(v8, {
		[panelType.Chat] = cframe3,
		[panelType.ChromeSubMenu] = uiGroupElementOffset,
		[panelType.ToolTipsContainer] = uiGroupElementOffset2,
	})
end

local function getDragBarOffsetForPanel(bottomBar: string, vector2_2: Vector2?, flag: boolean?, p: number?) -- 3 equivalent calls inferred from this helper
	local v

	if vector2_2 then
		v = vector2_2
	else
		local spatialPanelProps = v5[bottomBar].spatialPanelProps
		v = if spatialPanelProps then spatialPanelProps.partSize else vector2
	end

	local PANEL_TO_DRAGBAR = v3.PANEL_TO_DRAGBAR
	if p then
		PANEL_TO_DRAGBAR += p
	end
	local v9 = v8[bottomBar]
	if flag == true then
		v9 *= CFrame.Angles(0, -math.pi, 0)
	end

	local cframe = CFrame.new(0, -1 * panelDistanceWithSpacing(v, vector_2, PANEL_TO_DRAGBAR).Y, 0) -- inferred equivalent call

	return v9 * cframe
end

local v9 = {
	[spatialUIGroupType.MainUIGroup] = CFrame.new(
		0,
		v8[panelType.BottomBar].Y - 0.075 - 1 / 15,
		0
	),
}

if isInExperienceUIVREnabled then
	v9 = LuauPolyfill.Object.assign(v9, {
		[spatialUIGroupType.MainUIGroup] = getDragBarOffsetForPanel(panelType.BottomBar, vector, true),
		[spatialUIGroupType.ChatUIGroup] = getDragBarOffsetForPanel(panelType.Chat), -- inferred equivalent call
		[spatialUIGroupType.MenuUIGroup] = getDragBarOffsetForPanel(panelType.MoreMenu), -- inferred equivalent call
		[spatialUIGroupType.ChromeSubMenuUIGroup] = getDragBarOffsetForPanel(panelType.ChromeSubMenu, nil, true), -- inferred equivalent call
	})
end

return {
	SpatialUIType = spatialUIType,
	SpatialUIGroupType = spatialUIGroupType,
	PanelType = panelType,
	DEFAULT_VR_PANEL_SIZE = Vector2.new(10, 10),
	VR_PANEL_RESOLUTION_MULTIPLIER = v2,
	BOTTOM_BAR_BASE_PART_SIZE = 0.15,
	COMPAT_PANEL_PROPS_MAP = v5,
	SPATIAL_PANEL_POSITION_PROPS_MAP = v6,
	ROACT_PANEL_UIGROUP_MAP = v7,
	ROACT_PANEL_UIGROUP_ELEMENT_OFFSET_MAP = v8,
	UIGROUP_DRAGBAR_OFFSET_MAP = v9,
	UIGROUP_INITITIAL_ROTATION_MAP = v4,
	DRAG_BAR_SIZE = vector_2,
	BOTTOM_BAR_SIZE = vector,
	SPATIAL_TOOLTIP_SPACING = 2,
}