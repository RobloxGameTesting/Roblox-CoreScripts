local CorePackages = game:GetService("CorePackages")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local React = require(CorePackages.Packages.React)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local UIBlox = require(CorePackages.Packages.UIBlox)
local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)
local LeaderboardStore = require(CorePackages.Workspace.Packages.LeaderboardStore)
local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled
local Foundation = require(CorePackages.Packages.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useTokens = Foundation.Hooks.useTokens

local useLayoutValues = PlayerList.Common.useLayoutValues
local useStyle = UIBlox.Core.Style.useStyle

local EntryFrameView = PlayerList.Presentation.EntryFrameView
local StatEntryContainer = require(parent3.Components.Container.StatEntryContainer)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagFontFacePlayerList = SharedFlags.FFlagFontFacePlayerList
local FFlagPlayerListContrastingTeamText = PlayerList.Flags.FFlagPlayerListContrastingTeamText
local getContrastingContentStyle = PlayerList.Common.getContrastingContentStyle

local CellExtender = require(parent2.Presentation.CellExtender)

local function TeamEntryView(props)
	local layoutValues = useLayoutValues()
	local style = useStyle()
	local tokens = if FFlagFontFacePlayerList or FFlagPlayerListContrastingTeamText then useTokens() else nil

	local isSmallTouchDevice = props.isSmallTouchDevice or false
	local isDirectionalPreferred = props.isDirectionalPreferred or false

	local textStyle = style.Theme.TextEmphasis
	local nameTextSize = layoutValues.TeamNameTextSize

	local v
	if FFlagFontFacePlayerList then
		v = normalizeFontFace(tokens.Typography.CaptionLarge.Font)
	else
		v = style.Font.CaptionHeader.Font
	end
	if isDirectionalPreferred then
		textStyle = layoutValues.DefaultTextStyle
		nameTextSize = layoutValues.PlayerNameTextSize
		if FFlagFontFacePlayerList then
			v = normalizeFontFace(layoutValues.TeamEntryFont)
		else
			v = layoutValues.TeamEntryFont
		end
	end
	if FFlagPlayerListContrastingTeamText then
		local settings = style.Settings

		local transparency
		if isSmallTouchDevice then
			transparency = 0.5
		elseif isDirectionalPreferred then
			transparency = if layoutValues.BackgroundStyle then layoutValues.BackgroundStyle.Default.Transparency else 0
		else
			transparency = layoutValues.TeamEntryBackgroundTransparency
		end
		local color
		if Enabled() then
			color = style.Theme.BackgroundUIContrast.Color
		else
			color = style.Theme.BackgroundContrast.Color
		end
		local contrastingContentStyle = getContrastingContentStyle(props.teamColor, transparency, {
			Color3 = color,
			Transparency = (layoutValues.OverrideBackgroundTransparency or 0) * settings.PreferredTransparency,
		}, tokens.DarkMode.Content.Emphasis, tokens.LightMode.Content.Emphasis)
		textStyle = {
			Color = contrastingContentStyle.Color3,
			Transparency = contrastingContentStyle.Transparency,
			StrokeColor = textStyle.StrokeColor,
			StrokeTransparency = textStyle.StrokeTransparency,
		}
	end

	local backgroundStyle = React.useMemo(function()
		if isSmallTouchDevice then
			local settings = style.Settings
			return {
				Color = props.teamColor,
				Transparency = if FFlagPlayerListContrastingTeamText then 0.5 else settings.PreferredTransparency * 0.5,
			}
		end
		local v

		if isDirectionalPreferred then
			v = {
				Color = props.teamColor,
				Transparency =
					if layoutValues.BackgroundStyle then layoutValues.BackgroundStyle.Default.Transparency else 0,
			}
		else
			v = {
				Color = props.teamColor,
				Transparency = if FFlagPlayerListContrastingTeamText
					then layoutValues.TeamEntryBackgroundTransparency
					else layoutValues.TeamEntryBackgroundTransparency * style.Settings.PreferredTransparency,
			}
		end

		return v
	end, { isSmallTouchDevice, isDirectionalPreferred, props.teamColor, style, layoutValues })

	local overlayStyle = {
		Color = Color3.new(1, 1, 1),
		Transparency = 1,
	}

	local maxLeaderstats = layoutValues.MaxLeaderstats

	local signalState = SignalsReact.useSignalState(props.gameStats.getAllData)

	if isSmallTouchDevice then
		local children = {}

		children.UIListLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		})

		children.NameFrame = React.createElement("TextLabel", {
			Size = UDim2.new(0, layoutValues.PlayerNameSizeXMobile, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = if FFlagFontFacePlayerList then nil else v,
			FontFace = if FFlagFontFacePlayerList then v else nil,
			TextSize = nameTextSize,
			LayoutOrder = 0,
			TextColor3 = textStyle.Color,
			TextStrokeTransparency = textStyle.StrokeTransparency,
			TextStrokeColor3 = textStyle.StrokeColor,
			BackgroundTransparency = 1,
			Text = props.teamName,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, layoutValues.TeamEntryTextPaddingMobile),
			}),
		})

		for statName, state in signalState do
			if state.order(false) > maxLeaderstats then
				continue
			end

			local data = props.teamStats.getData(statName, false)
			children["GameStat_" .. statName] = React.createElement(StatEntryContainer, {
				statName = statName,
				stat = data,
				isTeamEntry = true,
				showStatTitle = false,
				textStyle = textStyle,
			})
		end

		return React.createElement(
			"Frame",
			{
				LayoutOrder = props.layoutOrder,
				Size = props.size,
				BackgroundColor3 = backgroundStyle.Color,
				BackgroundTransparency = backgroundStyle.Transparency,
				BorderSizePixel = 0,
				GroupTransparency = nil,
			},
			children
		)
	end

	local children = {}
	local udim
	if isDirectionalPreferred then
		udim = UDim.new(0, layoutValues.PlayerEntryPadding)
	end

	children.UIListLayout = React.createElement("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = udim,
	})

	children.NameFrame = React.createElement("Frame", {
		LayoutOrder = 0,
		Size = UDim2.new(0, props.entrySizeX, 0, layoutValues.TeamEntrySizeY),
		BackgroundTransparency = 1,
	}, {
		Shadow = React.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = layoutValues.ShadowImage,
			Position = UDim2.new(0, -layoutValues.ShadowSize, 0, 0),
			Size = UDim2.new(1, layoutValues.ShadowSize * 2, 1, layoutValues.ShadowSize),
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = layoutValues.ShadowSliceRect,
			Visible = isDirectionalPreferred,
		}),

		BGFrame = React.createElement(EntryFrameView, {
			size = UDim2.new(0, props.entrySizeX, 0, layoutValues.TeamEntrySizeY),
			isTeamFrame = true,
			backgroundStyle = backgroundStyle,
			overlayStyle = overlayStyle,
			doubleOverlay = false,
		}, {
			TeamName = React.createElement("TextLabel", {
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(1, 0, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Left,
				Font = if FFlagFontFacePlayerList then nil else v,
				FontFace = if FFlagFontFacePlayerList then v else nil,
				TextSize = nameTextSize,
				TextColor3 = textStyle.Color,
				TextStrokeTransparency = textStyle.StrokeTransparency,
				TextStrokeColor3 = textStyle.StrokeColor,
				BackgroundTransparency = 1,
				Text = props.teamName,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, {
				React.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, layoutValues.TeamEntryTextPadding),
				}),
			}),
		}),
	})

	for statName, state in signalState do
		if state.order(false) > maxLeaderstats then
			continue
		end

		local data = props.teamStats.getData(statName, false)
		children["GameStat_" .. statName] = React.createElement(StatEntryContainer, {
			statName = statName,
			stat = data,
			isTeamEntry = true,
			showStatTitle = false,
			backgroundStyle = backgroundStyle,
			overlayStyle = overlayStyle,
			doubleOverlay = false,
			textStyle = textStyle,
		})
	end

	if not isDirectionalPreferred then
		children.BackgroundExtender = React.createElement(CellExtender, {
			layoutOrder = 100,
			size = UDim2.new(0, layoutValues.ExtraContainerPadding, 1, 0),
			backgroundStyle = backgroundStyle,
			overlayStyle = overlayStyle,
			doubleOverlay = false,
		})
	end

	return React.createElement(
		"Frame",
		{
			Size = props.size,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = props.layoutOrder,
			GroupTransparency = nil,
		},
		children
	)
end

return React.memo(TeamEntryView)