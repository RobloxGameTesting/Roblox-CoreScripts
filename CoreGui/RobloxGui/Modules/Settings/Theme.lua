local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local FFlagResponsiveUnitsDeprecateTenFoot = require(CorePackages.Workspace.Packages.SharedFlags).FFlagResponsiveUnitsDeprecateTenFoot
local v = require(RobloxGui.Modules.TenFootInterface):IsEnabled() and not FFlagResponsiveUnitsDeprecateTenFoot
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts
local darkTheme = require(CorePackages.Workspace.Packages.Style).Themes.DarkTheme
local UIBlox = require(CorePackages.Packages.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local getIconSize = UIBlox.App.ImageSet.getIconSize
local IconSize = UIBlox.App.ImageSet.Enum.IconSize

local Display = require(CorePackages.Workspace.Packages.Display)
local getUIScale = Display.GetDisplayStore(false).getUIScale
local inGameMenu = require(CorePackages.Workspace.Packages.CoreScriptsCommon).Constants.InGameMenu

local defineFastFlag = game:DefineFastFlag("IncreaseUtilityRowTextSizeConsole", false)

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled

local sizes = {
	[Enum.FontSize.Size14] = Enum.FontSize.Size11,
	[Enum.FontSize.Size18] = Enum.FontSize.Size14,
	[Enum.FontSize.Size24] = Enum.FontSize.Size18,
	[Enum.FontSize.Size36] = Enum.FontSize.Size28,
	[Enum.FontSize.Size48] = Enum.FontSize.Size36,
}

local black = Color3.fromRGB(0, 0, 0)
local default = AppFonts.default:getDefault()
local size = sizes[Enum.FontSize.Size24]

local v2 = {
	MenuContainer = {
		Color = Color3.new(0, 0, 0),
		Transparency = 0.2,
	},
	IGM_TabSelection = {
		Color = Color3.new(1, 1, 1),
		Transparency = 0,
	},
	White = {
		Color = Color3.new(1, 1, 1),
		Transparency = 0,
	},
	IGM_Background = {
		Color = Color3.fromRGB(0, 0, 0),
		Transparency = 1,
	},
	IGM_Button = {
		Color = Color3.fromRGB(0, 0, 0),
		Transparency = 1,
	},
	IGM_ButtonNonInteractable = {
		Color = Color3.fromRGB(100, 100, 100),
		Transparency = 0,
	},
	IGM_ButtonHover = {
		Color = Color3.fromRGB(56, 57, 59),
		Transparency = 0,
	},
	IGM_Stroke = {
		Color = Color3.new(0.776, 0.776, 0.776),
		Transparency = 0,
	},
	IGM_Selected = {
		Color = Color3.fromRGB(217, 217, 217),
		Transparency = 0,
	},
	Player_RowSelection = {
		Color = Color3.new(0.396, 0.4, 0.408),
		Transparency = 0.9,
	},
}

local dict = {
	Confirmation_Font = {
		Font = AppFonts.default:getBold(),
		RelativeSize = sizes[Enum.FontSize.Size36],
		TextSize = 28.584000000000003,
	},
	Button_Font = {
		Font = AppFonts.default:getMedium(),
		RelativeSize = sizes[Enum.FontSize.Size24],
		TextSize = 17.468,
	},
	Username = {
		RelativeSize = if v then sizes[Enum.FontSize.Size24] else sizes[Enum.FontSize.Size18],
	},
	DisplayName = {
		RelativeSize = if v then Enum.FontSize.Size24 else Enum.FontSize.Size18,
		Font = AppFonts.default:getMedium(),
	},
	Settings_Font = { Font = AppFonts.default:getDefault() },
	Help_Title_Font = {
		Font = AppFonts.default:getMedium(),
		RelativeSize = sizes[Enum.FontSize.Size18],
	},
	Help_Text_Font = {
		Font = AppFonts.default:getDefault(),
		RelativeSize = sizes[Enum.FontSize.Size18],
		TextSize = 14.292000000000002,
	},
	Help_Gamepad_Font = { Font = AppFonts.default:getMedium() },
	Help_Touch_Font = {
		Font = AppFonts.default:getBold(),
		RelativeSize = sizes[Enum.FontSize.Size14],
	},
	Game_Settings_Font = {
		Font = AppFonts.default:getDefault(),
		RelativeSize = sizes[Enum.FontSize.Size24],
	},
	Conversation_Details_Font = {
		Font = AppFonts.default:getDefault(),
		TextSize = 12.704,
	},
	Utility_Text_Font = {
		Font = AppFonts.default:getDefault(),
		TextSize = 17.468,
	},
	Utility_Text_Small_Font = {
		Font = AppFonts.default:getDefault(),
		TextSize = 12.704,
	},
	Utility_Row_Small_Font = {
		Font = AppFonts.default:getDefault(),
		TextSize = 12.704,
	},
	Utility_Row_Font = {
		Font = AppFonts.default:getMedium(),
		TextSize = if defineFastFlag and v then 19.056 else 12.704,
	},

	Back_Button_Font = {
		Font = AppFonts.default:getSemibold(),
		TextSize = 19.056,
	},
	Semibold_Font = { Font = AppFonts.default:getSemibold() },
	Bold_Font = { Font = AppFonts.default:getMedium() },
}

setmetatable(v2, {
	__index = function(self, key)
		return darkTheme[key]
	end,
})

local dict2 = {
	SETTINGS_SHIELD = "IGM_Background",
	SETTINGS_SHIELD_TRANSPARENCY = "IGM_Background",

	SELECTION_TEXT_COLOR_NORMAL = "White",
	SELECTION_TEXT_COLOR_HIGHLIGHTED = "White",

	HubBarContainer = "IGM_Background",
	HubBarContainerTransparency = "IGM_Background",
	HubBarContainerHover = "IGM_Background",
	DarkenBackground = "Overlay",

	PlayerRowFrame = "BackgroundDefault",
	PlayerRowSelection = "Player_RowSelection",
	TabSelection = "IGM_TabSelection",

	DefaultButton = "IGM_Button",
	DefaultButtonHover = "IGM_ButtonHover",
	DefaultButtonStroke = "SecondaryDefault",
	WhiteButtonText = "SecondaryContent",

	MenuContainer = "BackgroundUIContrast",

	ControlInputText = "SystemPrimaryDefault",
	ControlInputStroke = "Divider",
	ControlInputBackground = "BackgroundDefault",
	ControlInputFocusedStroke = "IGM_TabSelection",

	InputActionBackground = "BackgroundUIDefault",

	IconButton = "UIDefault",
	IconButtonHover = "BackgroundOnHover",

	ImageButton = "Divider",

	RowFrameBackground = "BackgroundDefault",

	DropdownListBg = "BackgroundUIDefault",
	DropdownListFocusBg = "UIDefault",

	SELECTED_COLOR = "IGM_Selected",
	NON_SELECTED_COLOR = "BackgroundUIDefault",

	NotInteractableSelection = "UIEmphasis",

	Confirmation = "Confirmation_Font",
	Button = "Button_Font",
	SettingsHub = "Settings_Font",
	HelpTitle = "Help_Title_Font",
	HelpText = "Help_Text_Font",
	HelpGamepad = "Help_Gamepad_Font",
	HelpTouch = "Help_Touch_Font",
	GameSettings = "Game_Settings_Font",
	ConversationDetails = "Conversation_Details_Font",
	UtilityText = "Utility_Text_Font",
	UtilityRow = "Utility_Row_Font",
	UtilityRowSmall = "Utility_Row_Small_Font",
	UtilityTextSmall = "Utility_Text_Small_Font",
	BackButton = "Back_Button_Font",
	Semibold = "Semibold_Font",
	Bold = "Bold_Font",
	ShareLinkTitle = "Utility_Text_Font",

	ButtonNonInteractable = "IGM_ButtonNonInteractable",
}

local function getViewportSize()
	if _G.__TESTEZ_RUNNING_TEST__ then
		return Vector2.new(1024, 1024)
	end

	if not workspace.CurrentCamera then
		return nil
	end

	if
		workspace.CurrentCamera.ViewportSize == Vector2.new(0, 0)
		or workspace.CurrentCamera.ViewportSize == Vector2.new(1, 1)
	then
		return nil
	end

	return workspace.CurrentCamera.ViewportSize
end

local viewportSize = getViewportSize()

local v3 = viewportSize and UserInputService.TouchEnabled and (viewportSize.Y < 500 or viewportSize.X < 700)
local udims = {
	PaddingTop = UDim.new(0, 0),
	PaddingLeft = UDim.new(0, inGameMenu.HubPaddingX),
	PaddingRight = UDim.new(0, inGameMenu.HubPaddingX),
	PaddingBottom = UDim.new(0, inGameMenu.HubPaddingBottom),
}
local udims2 = {
	PaddingTop = UDim.new(0, 0),
	PaddingLeft = UDim.new(0, 12),
	PaddingRight = UDim.new(0, 12),
	PaddingBottom = UDim.new(0, 12),
}

local v4 = {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 10),
	Size = UDim2.new(0, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
}

local v5 = {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, 8),
	Size = UDim2.new(0, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
}

return {
	DefaultScrollBarThickness = 1,
	DefaultCornerRadius = UDim.new(0, 8),
	MenuContainerCornerRadius = UDim.new(0, 10),
	DefaultStokeThickness = 1,
	AlwaysShowBottomBar = function(): boolean
		return not v3
	end,
	TabHeaderIconPadding = 5,
	UseInspectAndBuyPanel = function()
		return v3
	end,
	HubPadding = function()
		local function fn() -- 1 equivalent call inferred from this helper
			local viewportSize = getViewportSize()

			return viewportSize and UserInputService.TouchEnabled and (viewportSize.Y < 500 or viewportSize.X < 700)
		end

		if fn() then -- inferred equivalent call
			return udims2
		end

		return udims
	end,

	MenuContainerPosition = function(object)
		if isInExperienceUIVREnabled and object then
			local menuContainerPositionOverride = object:getMenuContainerPositionOverride()
			if menuContainerPositionOverride then
				return menuContainerPositionOverride
			end
		end
		if v3 then
			return v5
		end
		return v4
	end,
	ExtraPageBottomPaddingMobile = 48,
	ButtonHeight = 36,
	LargeButtonHeight = 48,
	SelectorArrowButtonWidth = 32,

	Images = Images,
	getIconSize = getIconSize,
	IconSize = IconSize,
	SHIELD_INACTIVE_POSITION = UDim2.new(0, 0, 1, 36),
	viewportResized = function()
		viewportSize = getViewportSize()
		v3 = viewportSize and UserInputService.TouchEnabled and (viewportSize.Y < 500 or viewportSize.X < 700)
	end,
	color = function(key: string, color: Color3?)
		key = dict2[key] or key
		return if v2[key] then v2[key].Color else color or black
	end,
	transparency = function(key: string, value: number?)
		key = dict2[key] or key
		return if v2[key] then v2[key].Transparency else value or 0
	end,
	font = function(p, key: string?)
		if not key then
			return default
		end
		key = dict2[key] or key
		return if dict[key] then dict[key].Font else p or default
	end,
	fontSize = function(key, key2: string?)
		if not key2 then
			return sizes[key]
		end
		key2 = dict2[key2] or key2
		return if dict[key2] then dict[key2].RelativeSize else key or size
	end,
	textSize = function(p: number, kind: string?)
		local uiScale = getUIScale(false)
		if not kind then
			return p * 0.794 * uiScale
		end
		if v3 and kind == "UtilityRow" then
			kind = "UtilityRowSmall"
		elseif v3 and kind == "UtilityText" then
			kind = "UtilityTextSmall"
		end
		kind = dict2[kind] or kind
		if p ~= nil then
			if dict[kind] and dict[kind].TextSize then
				return dict[kind].TextSize * uiScale
			end
			return p * 0.794 * uiScale
		end
		if dict[kind] and dict[kind].TextSize then
			return dict[kind].TextSize
		end
		return p * 0.794 or 19
	end,

	hydrateLabel = function(state, key: string, key2: string)
		key = dict2[key] or key
		if v2[key] then
			local entry = v2[key]
			state.TextColor3 = entry.Color
			state.TextTransparency = entry.Transparency
		end

		if dict[key2] then
			local entry = dict[key]
			state.Font = entry.RelativeSize * 19.2
			state.TextSize = entry.TextSize
		end
	end,
	platformNameTextSize = 18,
	platformNameIconSize = UDim2.fromOffset(36, 36),
	selectionCursor = v2.SelectionCursor,
}