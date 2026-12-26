local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local React = require(CorePackages.Packages.React)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)
local LeaderboardStore = require(CorePackages.Workspace.Packages.LeaderboardStore)

local GameTranslator = require(RobloxGui.Modules.GameTranslator)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local useLayoutValues = PlayerList.Common.useLayoutValues
local useStyle = UIBlox.Core.Style.useStyle

local v = {
	showDivider = false,
	showBackground = false,
	backgroundTransparency = 1,
	useCustomTextColor = false,
	customTextColor = Color3.fromRGB(255, 255, 255),
	headerPaddingLeft = 15,
}

local function TitleBarView(p)
	local dict = {}
	for k, v2 in pairs(v) do
		dict[k] = p[k] ~= nil and p[k] or v2
	end
	for k, v2 in pairs(p) do
		dict[k] = v2
	end
	p = dict

	local layoutValues = useLayoutValues()
	local style = useStyle()

	local children = {}

	children.layout = React.createElement("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	})

	local xOffset = p.entrySizeX
	if p.isSmallTouchDevice then
		xOffset = layoutValues.PlayerNameSizeXMobile
	end

	local color = p.useCustomTextColor and p.customTextColor or style.Theme.TextMuted.Color

	local transparency = if p.useCustomTextColor then 0 else style.Theme.TextMuted.Transparency

	children.playersHeader = React.createElement("TextLabel", {
		LayoutOrder = 1,
		Size = UDim2.new(0, xOffset, 1, 0),
		Text = RobloxTranslator:FormatByKey("InGame.PlayerList.Players"),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		FontFace = normalizeFontFace(style.Tokens.Typography.CaptionSmall.Font),
		TextSize = layoutValues.TitleBarTextSize,
		TextTransparency = transparency,
		TextColor3 = color,
	}, {
		Padding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, p.headerPaddingLeft),
		}),
	})

	local maxLeaderstats = layoutValues.MaxLeaderstats
	local signalState = SignalsReact.useSignalState(p.gameStats.getAllData)

	for k, state in signalState do
		if state.order(false) > maxLeaderstats then
			continue
		end

		local text = GameTranslator:TranslateGameText(CoreGui, k)

		children["stat_" .. k] = React.createElement("TextLabel", {
			LayoutOrder = state.order(false) + 1,
			Size = UDim2.new(0, layoutValues.StatEntrySizeX, 1, 0),
			Text = text,
			BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			FontFace = normalizeFontFace(style.Tokens.Typography.CaptionSmall.Font),
			TextSize = layoutValues.TitleBarTextSize,
			TextTransparency = transparency,
			TextColor3 = color,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
	end

	local color2 = Color3.fromRGB(0, 0, 0)
	if p.showBackground then
		local enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled
		if enabled() then
			color2 = style.Theme.BackgroundUIContrast.Color
		else
			color2 = style.Theme.BackgroundContrast.Color
		end
	end
	local children2 = {}

	if p.showDivider then
		children2.Divider = React.createElement("Frame", {
			Visible = p.contentsVisible,
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			AnchorPoint = Vector2.new(0, 1),
			BackgroundTransparency = style.Theme.Divider.Transparency,
			BackgroundColor3 = style.Theme.Divider.Color,
			BorderSizePixel = 0,
		})
	end

	children2.ChildrenFrame = React.createElement("Frame", {
		Visible = p.contentsVisible,
		BackgroundTransparency = 1,
		Position = p.showBackground and UDim2.new(0, 0, 0, -2) or UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 1, 0),
	}, children)

	return React.createElement("Frame", {
		Size = p.size,
		LayoutOrder = p.layoutOrder,
		BackgroundTransparency = p.backgroundTransparency,
		BackgroundColor3 = color2,
		BorderSizePixel = 0,
	}, children2)
end

return React.memo(TitleBarView)