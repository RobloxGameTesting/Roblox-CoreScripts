local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local parent = GenericChallenges.Parent

local RunService = game:GetService("RunService")
local LocalizationService = game:GetService("LocalizationService")
local TextService = game:GetService("TextService")

local React = require(parent.React)

local InExperienceLocales = require(parent.InExperienceLocales)

local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode
local useTokens = Foundation.Hooks.useTokens

local normalizeFontFace = Foundation.Utility.normalizeFontFace

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceRegistry = FocusNavigationUtils.FocusNavigableSurfaceRegistry
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

game:DefineFastInt("RoCaptchaLoadingStatePaintFrames", 5)

local function DialogContent(props)
	local tokens = useTokens()

	local localization = React.useMemo(function()
		return InExperienceLocales.Localization.new(LocalizationService.RobloxLocaleId)
	end, {})
	local text = localization:Format("Feature.RoCaptchaChallenge.Title.Challenge")
	local localizationText = localization:Format("Feature.RoCaptchaChallenge.Content.JoinChallenge")
	local text2 = localization:Format("Feature.RoCaptchaChallenge.Action.Play")
	local text3 = localization:Format("Feature.RoCaptchaChallenge.Action.Cancel")

	local roCaptchaLoadingStatePaintFrames = game:GetFastInt("RoCaptchaLoadingStatePaintFrames")

	local waitForFrame = React.useMemo(function()
		return props.waitForFrame or function()
			for _ = 1, roCaptchaLoadingStatePaintFrames do
				RunService.Heartbeat:Wait()
			end
		end
	end, { props.waitForFrame, roCaptchaLoadingStatePaintFrames })

	local state, setState = React.useState(false)
	local ref = React.useRef(props.onJoin)
	ref.current = props.onJoin

	local ref2 = React.useRef(false)

	local callback = React.useCallback(function()
		setState(true)
	end, {})

	React.useEffect(function()
		if not state or ref2.current then
			return
		end

		if roCaptchaLoadingStatePaintFrames == 0 then
			ref2.current = true
			ref.current()
			return
		end
		local flag = false
		task.spawn(function()
			waitForFrame()
			if not flag and not ref2.current then
				ref2.current = true
				ref.current()
			end
		end)
		return function()
			flag = true
		end
	end, { state, waitForFrame, roCaptchaLoadingStatePaintFrames })

	local state2, setState2 = React.useState(Vector2.zero)

	local xLarge = tokens.Padding.XLarge
	local sum = xLarge + tokens.Padding.Medium
	local x = if state2.X > 1 then state2.X else 390
	local xOffset = math.min(x - sum * 2, 480)

	local headingMedium = tokens.Typography.HeadingMedium
	local bodyMedium = tokens.Typography.BodyMedium

	local labelMedium = tokens.Typography.LabelMedium

	local fontFace = React.useMemo(function()
		return normalizeFontFace(headingMedium.Font)
	end, { headingMedium.Font })
	local fontFace2 = React.useMemo(function()
		return normalizeFontFace(bodyMedium.Font)
	end, { bodyMedium.Font })
	local fontFace3 = React.useMemo(function()
		return normalizeFontFace(labelMedium.Font)
	end, { labelMedium.Font })

	local state3, setState3 = React.useState(false)
	React.useEffect(
		function()
			local flag = false
			local function markReady() -- 1 equivalent call inferred from this helper
				if not flag then
					setState3(true)
				end
			end
			local list = {
				{ font = fontFace, size = headingMedium.FontSize, text = text },
				{ font = fontFace2, size = bodyMedium.FontSize, text = localizationText },
				{ font = fontFace3, size = labelMedium.FontSize, text = text2 },
			}
			task.spawn(function()
				pcall(function()
					for _, item in list do
						if typeof(item.font) == "Font" then
							local getTextBoundsParams = Instance.new("GetTextBoundsParams")
							getTextBoundsParams.Text = item.text
							getTextBoundsParams.Font = item.font
							getTextBoundsParams.Size = item.size
							getTextBoundsParams.Width = 480
							TextService:GetTextBoundsAsync(getTextBoundsParams)
						end
					end
				end)
				markReady() -- inferred equivalent call
			end)
			task.delay(1.5, markReady)
			return function()
				flag = true
			end
		end,
		{
			fontFace,
			fontFace2,
			fontFace3,
			text,
			localizationText,
			text2,
			headingMedium.FontSize,
			bodyMedium.FontSize,
			labelMedium.FontSize,
		}
	)

	local surface_100 = tokens.Color.Surface.Surface_100
	local actionEmphasis = tokens.Color.ActionEmphasis
	local actionStandard = tokens.Color.ActionStandard
	local size_1000 = tokens.Size.Size_1000

	local footer = React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, size_1000),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		CancelButton = React.createElement("TextButton", {
			Size = UDim2.new(0.5, -4, 1, 0),
			BackgroundColor3 = actionStandard.Background.Color3,
			BackgroundTransparency = if state3 then actionStandard.Background.Transparency else 1,
			AutoButtonColor = true,
			Text = text3,
			TextColor3 = actionStandard.Foreground.Color3,
			TextTransparency = if state3 then 0 else 1,
			TextSize = labelMedium.FontSize,
			FontFace = fontFace3,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			[React.Event.Activated] = props.onAbandon,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, tokens.Radius.Medium) }),
		}),
		JoinButton = React.createElement("TextButton", {
			Size = UDim2.new(0.5, -4, 1, 0),

			BackgroundColor3 = actionEmphasis.Background.Color3,
			BackgroundTransparency = if not state3 then 1
				elseif state then 0.5
				else actionEmphasis.Background.Transparency,
			AutoButtonColor = not state,
			Active = not state,
			Text = text2,
			TextColor3 = actionEmphasis.Foreground.Color3,
			TextTransparency = if not state3 then 1 elseif state then 0.5 else 0,
			TextSize = labelMedium.FontSize,
			FontFace = fontFace3,
			BorderSizePixel = 0,
			LayoutOrder = 2,
			[React.Event.Activated] = function()
				if not state then
					callback()
				end
			end,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, tokens.Radius.Medium) }),
		}),
	})

	return React.createElement(React.Fragment, nil, {
		Backdrop = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = tokens.Color.Common.Backdrop.Color3,

			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 1,
			[React.Change.AbsoluteSize] = function(guiObject)
				setState2(guiObject.AbsoluteSize)
			end,
		}),
		Card = React.createElement("Frame", {
			Size = UDim2.new(0, xOffset, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundColor3 = surface_100.Color3,

			BackgroundTransparency = if state3 then surface_100.Transparency else 1,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, tokens.Radius.Large) }),
			Stroke = React.createElement("UIStroke", {
				Color = tokens.Color.Stroke.Default.Color3,
				Transparency = if state3 then tokens.Color.Stroke.Default.Transparency else 1,
				Thickness = 1,
			}),
			Padding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, xLarge),
				PaddingBottom = UDim.new(0, xLarge),
				PaddingLeft = UDim.new(0, xLarge),
				PaddingRight = UDim.new(0, xLarge),
			}),
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				Padding = UDim.new(0, tokens.Padding.Large),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Title = React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Text = text,
				TextColor3 = tokens.Color.Content.Emphasis.Color3,
				TextTransparency = if state3 then 0 else 1,
				TextSize = headingMedium.FontSize,
				FontFace = fontFace,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 1,
			}),
			Body = React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Text = localizationText,
				TextColor3 = tokens.Color.Content.Default.Color3,
				TextTransparency = if state3 then 0 else 1,
				TextSize = bodyMedium.FontSize,
				FontFace = fontFace2,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 2,
			}),
			Footer = footer,
		}),
	})
end

local function RoCaptchaChallengeView(props)
	local focusNavigationService = React.useMemo(function()
		return ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
	end, {})

	return React.createElement(
		"ScreenGui",
		{
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = 200,
			IgnoreGuiInset = true,
			OnTopOfCoreBlur = true,
		},
		{
			FoundationRoot = React.createElement(FoundationProvider, { colorMode = ColorMode.Dark }, {
				FocusNavigationProvider = React.createElement(
					ReactFocusNavigation.FocusNavigationContext.Provider,
					{ value = focusNavigationService },
					{
						FocusNavigationRegistryProvider = React.createElement(
							FocusNavigableSurfaceRegistry.Provider,
							nil,
							{
								FocusNavigableSurface = React.createElement(FocusRoot, {
									surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.ModerationOverlay,
									isIsolated = true,
									isAutoFocusRoot = true,
								}, {
									Content = React.createElement(DialogContent, {
										onJoin = props.onJoin,
										onAbandon = props.onAbandon,
										waitForFrame = props.waitForFrame,
									}),
								}),
							}
						),
					}
				),
			}),
		}
	)
end

return RoCaptchaChallengeView