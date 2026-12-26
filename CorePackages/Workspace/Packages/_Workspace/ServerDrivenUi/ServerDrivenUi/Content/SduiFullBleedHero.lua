local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local getTestId = require(parent.RoactUtils).getTestId
local Responsive = require(parent.Responsive)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local VideoUtils = require(parent.VideoUtils)

local FFlagLuaAppSduiFullBleedHeroThemeBackground = require(parent.SharedFlags).FFlagLuaAppSduiFullBleedHeroThemeBackground

local ThemeBackground = if FFlagLuaAppSduiFullBleedHeroThemeBackground then require(parent.ThemeBackground) else nil

local SduiGameVideoThumbnail = require(ServerDrivenUi.Content.SduiGameVideoThumbnail)
local getSduiFullBleedHeroFades = require(ServerDrivenUi.Content.getSduiFullBleedHeroFades)

local GetInputModeStore = Responsive.GetInputModeStore
local useTokens = Foundation.Hooks.useTokens
local VideoEndReason = VideoUtils.AnalyticsEnums.VideoEndReason

local function getMediaHeight(x: number): number -- 2 equivalent calls inferred from this helper
	return math.ceil(x / (16 / 9))
end

local function SduiFullBleedHero(props)
	local tokens = useTokens()
	local universeId = props.universeId or ""
	local placeId = props.placeId or ""

	local ref = React.useRef(nil)

	local state, setState = React.useBinding({
		heroWidth = 0,
		heroHeight = 0,
		leftBleed = 0,
		rightBleed = 0,
		topBleed = 0,
	})
	local isHovered, setIsHovered = React.useState(false)
	local isSelected, setIsSelected = React.useState(false)

	local callback = React.useCallback(function()
		local current = ref.current
		if current == nil then
			return
		end
		local current2 = if props.verticalScrollingFrameRef then props.verticalScrollingFrameRef.current else nil

		local state = {
			heroWidth = current.AbsoluteSize.X,
			heroHeight = current.AbsoluteSize.Y,
			leftBleed = 0,
			rightBleed = 0,
			topBleed = 0,
		}
		if current2 then
			local absolutePosition = current.AbsolutePosition
			local currentAbsolutePosition = current2.AbsolutePosition
			local x = current2.AbsoluteWindowSize.X
			local y = absolutePosition.Y - currentAbsolutePosition.Y + current2.CanvasPosition.Y
			state.leftBleed = math.max(0, absolutePosition.X - currentAbsolutePosition.X)
			state.rightBleed = math.max(
				0,
				currentAbsolutePosition.X + x - (absolutePosition.X + current.AbsoluteSize.X)
			)
			state.topBleed = math.max(0, y)
		end
		setState(state)
	end, { setState, props.verticalScrollingFrameRef })

	React.useEffect(function()
		callback()
		local current = if props.verticalScrollingFrameRef then props.verticalScrollingFrameRef.current else nil
		if current == nil then
			return nil
		end
		local absoluteWindowSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteWindowSize")
			:Connect(callback)
		return function()
			absoluteWindowSizeChangedConnection:Disconnect()
		end
	end, { callback, props.verticalScrollingFrameRef })

	local onActivated = props.onActivated
	local callback2 = React.useCallback(function()
		local videoPlaybackContext = props.sduiContext.videoPlaybackContext
		if videoPlaybackContext then
			videoPlaybackContext.videoPlaybackCoordinator:reset(VideoEndReason.TileClicked, nil, universeId, nil)
		end
		if onActivated then
			onActivated()
		end
	end, { onActivated, props.sduiContext, universeId })

	local callback3 = React.useCallback(function()
		if GetInputModeStore(false).getPreferredInputType(false) == Responsive.Input.Pointer then
			setIsHovered(true)
		end
	end, {})
	local callback4 = React.useCallback(function()
		setIsHovered(false)
	end, {})

	local callback5 = React.useCallback(function()
		setIsSelected(true)
	end, {})
	local callback6 = React.useCallback(function()
		setIsSelected(false)
	end, {})

	local color3 = tokens.Color.Surface.Surface_0.Color3

	local hasThemeBackground
	if FFlagLuaAppSduiFullBleedHeroThemeBackground then
		hasThemeBackground = ThemeBackground.useThemeBackground() ~= nil
	end

	local sduiFullBleedHeroFades = React.useMemo(
		function()
			return getSduiFullBleedHeroFades(
				props.bottomFadeEasingExponent,
				props.cornerScrimEasingExponent,
				if FFlagLuaAppSduiFullBleedHeroThemeBackground then props.themeFadeEasingExponent else nil
			)
		end,
		{
			props.bottomFadeEasingExponent,
			props.cornerScrimEasingExponent,
			if FFlagLuaAppSduiFullBleedHeroThemeBackground then props.themeFadeEasingExponent else nil,
		}
	)
	local backgroundBottomBleed = props.backgroundBottomBleed or 0
	local bottomFadeHeight = props.bottomFadeHeight or 0

	local themeFadeHeight =
		if FFlagLuaAppSduiFullBleedHeroThemeBackground then hasThemeBackground and props.themeFadeHeight or 0 else nil

	local result = React.useMemo(
		function()
			return {
				fadePosition = state:map(function(data): UDim2
					local sum = data.heroHeight + data.topBleed + backgroundBottomBleed
					local mediaHeight = getMediaHeight(math.ceil(data.heroWidth + data.leftBleed + data.rightBleed)) -- inferred equivalent call
					return UDim2.new(0, 0, 1, -math.max(sum - mediaHeight, 0))
				end),
				mediaSize = state:map(function(data): UDim2
					local xOffset = math.ceil(data.heroWidth + data.leftBleed + data.rightBleed)
					return UDim2.fromOffset(xOffset, getMediaHeight(xOffset)) -- inferred equivalent call
				end),
				backgroundPosition = state:map(function(value)
					return UDim2.fromOffset(-value.leftBleed, -value.topBleed)
				end),
				backgroundSize = state:map(function(data)
					return UDim2.new(1, data.leftBleed + data.rightBleed, 1, data.topBleed + backgroundBottomBleed)
				end),
				themeFadePosition = if FFlagLuaAppSduiFullBleedHeroThemeBackground and themeFadeHeight ~= nil and themeFadeHeight > 0
					then state:map(function(value)
						return UDim2.new(0, -value.leftBleed, 1, backgroundBottomBleed)
					end)
					else nil,

				themeFadeSize = if FFlagLuaAppSduiFullBleedHeroThemeBackground and themeFadeHeight ~= nil and themeFadeHeight > 0
					then state:map(function(value)
						return UDim2.new(1, value.leftBleed + value.rightBleed, 0, themeFadeHeight)
					end)
					else nil,
			}
		end,
		{
			state,
			backgroundBottomBleed,
			if FFlagLuaAppSduiFullBleedHeroThemeBackground then themeFadeHeight else nil,
		}
	)

	local image
	if props.backgroundImage ~= nil and props.backgroundImage ~= "" then
		image = React.createElement("ImageLabel", {
			Size = result.mediaSize,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = props.backgroundImage,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 1,
		})
	end

	local background = React.createElement("Frame", {
		BackgroundColor3 = color3,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 1,
		Position = result.backgroundPosition,
		Size = result.backgroundSize,
	}, {
		Image = image,
		MediaCover = React.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = result.mediaSize,
			ZIndex = 2,
		}, {
			Media = React.createElement(SduiGameVideoThumbnail, {
				sduiContext = props.sduiContext,
				analyticsContext = props.analyticsContext,
				videoPlayer = props.videoPlayer,
				universeId = universeId,
				placeId = placeId,
				cornerRadius = 0,
				isHovered = isHovered,
				isSelected = isSelected,
				playbackCandidateRef = ref,
				isUserIntentModeAutoplayCandidate = props.isUserIntentModeAutoplayCandidate ~= false,
			}),
		}),
		CornerScrim = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color3,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, {
			Gradient = React.createElement("UIGradient", {
				Rotation = props.cornerScrimRotation or -70,
				Transparency = sduiFullBleedHeroFades.cornerScrimTransparency,
			}),
		}),
		BottomFade = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = result.fadePosition,
			Size = UDim2.new(1, 0, 0, bottomFadeHeight),
			BackgroundColor3 = color3,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, {
			Gradient = React.createElement("UIGradient", {
				Rotation = 90,
				Transparency = sduiFullBleedHeroFades.bottomFadeTransparency,
			}),
		}),
	})

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		ref = ref,
		[React.Change.AbsoluteSize] = callback,
		[React.Event.MouseEnter] = callback3,
		[React.Event.MouseLeave] = callback4,
		[React.Tag] = getTestId(props.testId or "sdui-full-bleed-hero"),
	}, {
		Background = background,
		ThemeFade = if FFlagLuaAppSduiFullBleedHeroThemeBackground and themeFadeHeight ~= nil and themeFadeHeight > 0 and sduiFullBleedHeroFades.themeFadeTransparency
			then React.createElement("Frame", {
				Position = result.themeFadePosition,
				Size = result.themeFadeSize,
				BackgroundColor3 = color3,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ZIndex = 1,
			}, {
				Gradient = React.createElement("UIGradient", {
					Rotation = 90,
					Transparency = sduiFullBleedHeroFades.themeFadeTransparency,
				}),
			})
			else nil,

		TapTarget = React.createElement("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Selectable = true,
			SelectionImageObject = props.sduiContext.dependencies.cursors.tileCursor,
			ZIndex = 2,
			[React.Event.Activated] = callback2,
			[React.Event.SelectionGained] = callback5,
			[React.Event.SelectionLost] = callback6,
		}),
		Content = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, { ContentComponent = props.contentComponent }),
	})
end

return SduiFullBleedHero