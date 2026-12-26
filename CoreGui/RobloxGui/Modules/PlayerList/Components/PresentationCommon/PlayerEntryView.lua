local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local Cryo = require(CorePackages.Packages.Cryo)
local React = require(CorePackages.Packages.React)
local Signals = require(CorePackages.Packages.Signals)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local UIBlox = require(CorePackages.Packages.UIBlox)

local InExperienceCapabilities = require(CorePackages.Workspace.Packages.InExperienceCapabilities).InExperienceCapabilities
local SharedFlags = CorePackages.Workspace.Packages.SharedFlags
local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)
local LeaderboardStore = require(CorePackages.Workspace.Packages.LeaderboardStore)
local PlayerIconInfoStore = require(CorePackages.Workspace.Packages.PlayerIconInfoStore)
local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled

local useLayoutValues = PlayerList.Common.useLayoutValues
local useStyle = UIBlox.Core.Style.useStyle

local Foundation = require(CorePackages.Packages.Foundation)
local ControlState = Foundation.Enums.ControlState
local View = Foundation.View
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useTokens = Foundation.Hooks.useTokens

local EntryFrameView = PlayerList.Presentation.EntryFrameView
local StatEntryContainer = require(parent3.Components.Container.StatEntryContainer)

local CellExtender = require(parent2.Presentation.CellExtender)
local PlayerIcon = require(parent.PlayerIcon)
local PlayerNameTag = require(parent2.Presentation.PlayerNameTag)

local Constants = PlayerList.Common.Constants

local GetFFlagGateLeaderboardPlayerDropdownViaGUAC = require(SharedFlags).GetFFlagGateLeaderboardPlayerDropdownViaGUAC

local v = {
	Transparency = 1,
	Color = Color3.new(1, 1, 1),
}

local function iconAndName(props)
	return React.createElement(React.Fragment, {}, {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, props.layoutValues.InitalPlayerEntryPadding),
		}),

		InitalPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, props.layoutValues.InitalPlayerEntryPadding),
		}),

		PlayerIcon = React.createElement(PlayerIcon, {
			player = props.player,
			playerIconInfo = props.playerIconInfo,
			playerRelationship = props.playerRelationship,
			layoutOrder = 1,
		}),

		PlayerName = React.createElement(PlayerNameTag, {
			player = props.player,
			isTitleEntry = props.titlePlayerEntry,
			isHovered = props.isHovered,
			textStyle = props.textStyle,
			textFont = props.playerNameFont,
			layoutOrder = 3,
		}),
	})
end

iconAndName = React.memo(iconAndName)

local function playerEntryChildren(props)
	local isSmallTouchDevice = props.isSmallTouchDevice or false
	local isDirectionalPreferred = props.isDirectionalPreferred or false
	local layoutValues = props.layoutValues
	local textStyle = props.textStyle
	local playerNameFont = props.playerNameFont
	local isHovered = props.isHovered
	local backgroundStyle = props.backgroundStyle
	local overlayStyle = props.overlayStyle
	local isPressed = props.isPressed
	local gameStats = props.gameStats
	local playerStats = props.playerStats

	local children = {}

	local props2 = {
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	}

	if isDirectionalPreferred then
		props2.Padding = UDim.new(0, layoutValues.PlayerEntryPadding)
	end

	children.Layout = React.createElement("UIListLayout", props2)

	local children2 = React.createElement(iconAndName, {
		player = props.player,
		playerIconInfo = props.playerIconInfo,
		playerRelationship = props.playerRelationship,
		titlePlayerEntry = props.titlePlayerEntry,
		isHovered = isHovered,
		textStyle = textStyle,
		playerNameFont = playerNameFont,
		layoutValues = layoutValues,
	})

	local props3 = {
		LayoutOrder = 0,
		BackgroundTransparency = 1,
	}

	if isSmallTouchDevice then
		props3.Size = UDim2.new(0, layoutValues.PlayerNameSizeXMobile, 0, layoutValues.PlayerEntrySizeY)
	else
		props3.Size = UDim2.new(0, props.entrySizeX, 0, layoutValues.PlayerEntrySizeY)
	end

	children.NameFrame = React.createElement("Frame", props3, children2)

	if isDirectionalPreferred then
		children.NameFrame = React.createElement("Frame", props3, {
			Shadow = React.createElement("ImageLabel", {
				BackgroundTransparency = 1,
				Image = layoutValues.ShadowImage,
				Position = UDim2.new(0, -layoutValues.ShadowSize, 0, 0),
				Size = UDim2.new(1, layoutValues.ShadowSize * 2, 1, layoutValues.ShadowSize),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = layoutValues.ShadowSliceRect,
				Visible = isDirectionalPreferred,
			}),
			BackgroundFrame = React.createElement(EntryFrameView, props.backgroundFrameProps, children2),
		})
	end

	local maxLeaderstats = layoutValues.MaxLeaderstats
	local state = {
		isTeamEntry = false,
		showStatTitle = props.titlePlayerEntry and isDirectionalPreferred,
		textStyle = textStyle,
	}

	if isDirectionalPreferred then
		state.backgroundStyle = backgroundStyle
		state.overlayStyle = overlayStyle
		state.doubleOverlay = isPressed
	end

	local signalState = SignalsReact.useSignalState(Signals.createComputed(function(p)
		return if gameStats then gameStats.getAllData(p) else {}
	end))

	local signalState2 = SignalsReact.useSignalState(Signals.createComputed(function(p)
		return if playerStats then playerStats.getAllData(p) else {}
	end))

	for statName, state2 in signalState do
		if state2.order(false) > maxLeaderstats then
			continue
		end

		children["GameStat_" .. statName] = React.createElement(
			StatEntryContainer,
			Cryo.Dictionary.join(state, {
				statName = statName,
				stat = signalState2[statName],
			})
		)
	end

	if not isSmallTouchDevice and not isDirectionalPreferred then
		children.BackgroundExtender = React.createElement(CellExtender, {
			layoutOrder = 100,
			size = UDim2.new(0, layoutValues.ExtraContainerPadding, 1, 0),
			backgroundStyle = {
				Color = Color3.new(1, 1, 1),
				Transparency = 1,
			},
			overlayStyle = {
				Color = Color3.new(1, 1, 1),
				Transparency = 1,
			},
			doubleOverlay = isPressed,
		})
	end
	return React.createElement(React.Fragment, {}, children)
end

playerEntryChildren = React.memo(playerEntryChildren)

local function PlayerEntryView(props)
	local signalBinding = SignalsReact.useSignalBinding(Signals.createComputed(function(p)
		return props.playerData.order(p) * 2 - 1
	end))

	local layoutOrder = React.useMemo(function()
		return if props.layoutOrder then props.layoutOrder else signalBinding
	end, { props.layoutOrder, signalBinding })

	local isHovered, setIsHovered = React.useState(false)
	local state, setState = React.useState(false)

	local ref = React.useRef(nil)

	local enabled = Enabled()
	local layoutValues = useLayoutValues()
	local style = useStyle()
	local tokens = useTokens()
	local size
	if props.size then
		size = props.size
	else
		size = UDim2.new(1, layoutValues.EntryXOffset, 0, layoutValues.PlayerEntrySizeY)
	end

	local isSmallTouchDevice = props.isSmallTouchDevice
	local isTenFoot = layoutValues.IsTenFoot
	local isLocalPlayer = props.player == Players.LocalPlayer

	local onActivated = React.useCallback(function()
		if not props.openDropdown or not props.closeDropdown then
			return
		end

		if props.dropdownOpen and props.selectedPlayer == props.player then
			props.closeDropdown()
		else
			if props.setSelectedPlayerId then
				if props.titlePlayerEntry then
					props.setSelectedPlayerId(Constants.SELECTED_TITLE_PLAYER_ID)
				else
					props.setSelectedPlayerId(props.player.UserId)
				end
			end

			if GetFFlagGateLeaderboardPlayerDropdownViaGUAC() then
				if InExperienceCapabilities.canViewPlayerDropdownInLeaderboard then
					props.openDropdown(props.player)
					if ref.current then
						local vector2 = Vector2.new(ref.current.AbsolutePosition.Y, ref.current.AbsoluteSize.Y)
						if props.setDropDownPlayerDimensionY then
							props.setDropDownPlayerDimensionY(vector2)
						end
					end
				end
			else
				props.openDropdown(props.player)
				if ref.current then
					local vector2 = Vector2.new(ref.current.AbsolutePosition.Y, ref.current.AbsoluteSize.Y)
					if props.setDropDownPlayerDimensionY then
						props.setDropDownPlayerDimensionY(vector2)
					end
				end
			end
		end
	end, {
		props.dropdownOpen,
		props.selectedPlayer,
		props.player,
		props.openDropdown,
		props.closeDropdown,
		props.setDropDownPlayerDimensionY,
		props.titlePlayerEntry,
		props.setSelectedPlayerId,
		ref.current,
	})

	local onStateChanged = React.useCallback(function(p)
		if p == ControlState.Pressed or p == ControlState.SelectedPressed then
			setState(true)
		elseif p == ControlState.Hover or p == ControlState.Selected then
			setIsHovered(true)
		elseif p == ControlState.Default then
			setIsHovered(false)
			setState(false)
		end
	end, {})

	local result = React.useMemo(function()
		local color
		if enabled then
			color = style.Theme.BackgroundUIContrast.Color
		else
			color = style.Theme.BackgroundContrast.Color
		end
		return {
			Color = color,
			Transparency = 1,
		}
	end, { enabled, isTenFoot })

	local result2 = React.useMemo(function()
		return {
			Color = layoutValues.RowHoverColor,
			Transparency = 0.8,
		}
	end, { layoutValues })

	local result3 = React.useMemo(function()
		return {
			Color = layoutValues.RowDefaultColor,
			Transparency = 0.8,
		}
	end, { layoutValues })

	local callback = React.useCallback(function()
		if isSmallTouchDevice then
			return (isHovered or state) and result2 or result3
		end

		if not isTenFoot then
			return result
		end

		local v = props.dropdownOpen and props.selectedPlayer == props.player

		if props.titlePlayerEntry and layoutValues.BackgroundStyle then
			if isHovered and layoutValues.BackgroundStyle.HoveredTitle then
				return layoutValues.BackgroundStyle.HoveredTitle
			elseif layoutValues.BackgroundStyle.Title then
				return layoutValues.BackgroundStyle.Title
			end
		end

		if v and layoutValues.BackgroundStyle and layoutValues.BackgroundStyle.Selected then
			return layoutValues.BackgroundStyle.Selected or layoutValues.BackgroundStyle.Default
		end

		if isHovered and layoutValues.BackgroundStyle and layoutValues.BackgroundStyle.Hovered then
			return layoutValues.BackgroundStyle.Hovered
		end

		if layoutValues.BackgroundStyle and layoutValues.BackgroundStyle.Default then
			return layoutValues.BackgroundStyle.Default
		end

		return result
	end, {
		result,
		isSmallTouchDevice,
		props.dropdownOpen,
		props.selectedPlayer,
		props.player,
		props.titlePlayerEntry,
		isHovered,
		state,
	})

	local callback2 = React.useCallback(function()
		if isTenFoot then
			if isHovered then
				return layoutValues.HoveredTextStyle, layoutValues.PlayerNameTextSize
			end
			return layoutValues.DefaultTextStyle, layoutValues.PlayerNameTextSize
		end
		if isLocalPlayer then
			return style.Theme.TextEmphasis, layoutValues.PlayerNameTextSize
		end

		return style.Theme.TextDefault, layoutValues.PlayerNameTextSize
	end, {
		isHovered,
		isLocalPlayer,
		isTenFoot,
		layoutValues,
		style,
	})

	local callback3 = React.useCallback(function()
		if not isTenFoot then
			local v2 = props.dropdownOpen and props.selectedPlayer == props.player
			if state then
				return style.Theme.BackgroundOnPress
			elseif v2 then
				return style.Theme.BackgroundOnPress
			elseif isHovered then
				return style.Theme.BackgroundOnHover
			end
		end

		return v
	end, {
		isHovered,
		state,
		props.dropdownOpen,
		props.selectedPlayer,
		props.player,
		style,
		isTenFoot,
	})

	local playerNameFont = React.useMemo(function()
		if isSmallTouchDevice then
			if isLocalPlayer then
				return {
					Font = style.Font.CaptionHeader.Font,
					FontFace = normalizeFontFace(tokens.Typography.CaptionMedium.Font),
					Size = layoutValues.PlayerNameTextSize,
					MinSize = layoutValues.PlayerNameTextSize,
				}
			end
			return {
				Font = style.Font.CaptionBody.Font,
				FontFace = normalizeFontFace(tokens.Typography.BodySmall.Font),
				Size = layoutValues.PlayerNameTextSize,
				MinSize = layoutValues.PlayerNameTextSize,
			}
		end

		if isTenFoot then
			if props.titlePlayerEntry then
				return {
					Font = layoutValues.TitlePlayerEntryFont,
					FontFace = normalizeFontFace(layoutValues.TitlePlayerEntryFont),
					Size = layoutValues.PlayerNameTextSize,
					MinSize = layoutValues.PlayerNameTextSize,
				}
			end
			return {
				Font = layoutValues.PlayerEntryFont,
				FontFace = normalizeFontFace(layoutValues.PlayerEntryFont),
				Size = layoutValues.PlayerNameTextSize,
				MinSize = layoutValues.PlayerNameTextSize,
			}
		end

		if isLocalPlayer then
			return {
				Font = style.Font.CaptionHeader.Font,
				FontFace = normalizeFontFace(tokens.Typography.CaptionMedium.Font),
				Size = style.Font.CaptionHeader.RelativeSize * style.Font.BaseSize,
				MinSize = style.Font.Footer.RelativeMinSize * style.Font.BaseSize,
			}
		end

		return {
			Font = style.Font.CaptionBody.Font,
			FontFace = normalizeFontFace(tokens.Typography.BodySmall.Font),
			Size = style.Font.CaptionBody.RelativeSize * style.Font.BaseSize,
			MinSize = style.Font.Footer.RelativeMinSize * style.Font.BaseSize,
		}
	end, { isSmallTouchDevice, isTenFoot, isLocalPlayer, style, layoutValues, tokens })

	local backgroundStyle = callback()
	local textStyle = callback2()
	local overlayStyle = callback3()

	local backgroundFrameProps = React.useMemo(function()
		return {
			size = UDim2.new(0, props.entrySizeX, 0, layoutValues.PlayerEntrySizeY),
			isTeamFrame = false,
			backgroundStyle = backgroundStyle,
			overlayStyle = overlayStyle,
			doubleOverlay = state,
			onActivated = onActivated,
			onStateChanged = onStateChanged,
		}
	end, {
		props.entrySizeX,
		layoutValues.PlayerEntrySizeY,
		backgroundStyle,
		overlayStyle,
		state,
		onActivated,
		onStateChanged,
	})

	local props2 = React.useMemo(function()
		return {
			isSmallTouchDevice = isSmallTouchDevice,
			isDirectionalPreferred = isTenFoot,
			layoutValues = layoutValues,
			textStyle = textStyle,
			playerNameFont = playerNameFont,
			isHovered = isHovered,
			backgroundStyle = backgroundStyle,
			overlayStyle = overlayStyle,
			isPressed = state,
			player = props.player,
			playerIconInfo = props.playerIconInfo,
			playerRelationship = props.playerRelationship,
			titlePlayerEntry = props.titlePlayerEntry,
			entrySizeX = props.entrySizeX,
			gameStats = props.gameStats,
			playerStats = props.playerData.stats,
			backgroundFrameProps = backgroundFrameProps,
		}
	end, {
		isSmallTouchDevice,
		isTenFoot,
		layoutValues,
		textStyle,
		playerNameFont,
		isHovered,
		backgroundStyle,
		overlayStyle,
		state,
		props.player,
		props.playerIconInfo,
		props.playerRelationship,
		props.titlePlayerEntry,
		props.entrySizeX,
		props.playerData.stats,
		props.gameStats,
		backgroundFrameProps,
	})

	React.useEffect(function()
		return function()
			if props.unregisterPlayerInstance then
				props.unregisterPlayerInstance(props.player.UserId)
			end
		end
	end, { props.unregisterPlayerInstance, props.player })

	local ref2 = React.useCallback(function(current)
		if props.registerPlayerInstance then
			props.registerPlayerInstance(props.player.UserId, current, props.playerData.order)
		end

		ref.current = current
	end, { props.player, props.playerData, props.registerPlayerInstance })

	if isSmallTouchDevice then
		return React.createElement(View, {
			Size = size,
			BackgroundColor3 = backgroundStyle.Color,
			BackgroundTransparency = backgroundStyle.Transparency,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			Image = "",
			LayoutOrder = layoutOrder,
			ref = ref2,
			onActivated = onActivated,
			onStateChanged = onStateChanged,
		}, {
			ChildrenFrame = React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = 1,
			}, React.createElement(playerEntryChildren, props2)),
		})
	end
	if isTenFoot then
		return React.createElement("Frame", {
			Size = size,
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
			ref = ref2,
		}, React.createElement(playerEntryChildren, props2))
	end
	return React.createElement("Frame", {
		Size = size,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		ref = ref2,
	}, {
		PlayerEntryContentFrame = React.createElement(
			EntryFrameView,
			Cryo.Dictionary.join(backgroundFrameProps, {
				size = UDim2.new(1, 0, 0, layoutValues.PlayerEntrySizeY),
			}),
			React.createElement(playerEntryChildren, props2)
		),
	})
end

return React.memo(PlayerEntryView)