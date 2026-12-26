local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local parent = GenericChallenges.Parent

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

local DeniedMetadata = require(script.Parent.DeniedMetadata)
local DeniedPrompt = DeniedMetadata.DeniedPrompt

local byPrompt = {
	[DeniedPrompt.WasmGameJoinRedirect] = {
		title = "Feature.Denied.Denied.Wasm.GameJoin.Header",
		body = "Feature.Denied.Denied.Wasm.GameJoin.Body",
	},
	[DeniedPrompt.WasmInExpDeny] = {
		title = "Feature.Denied.Denied.Wasm.InExperienceFeature.Header",
		body = "Feature.Denied.Denied.Wasm.InExperienceFeature.Body",
	},
}

local function getCopy(prompt: string?, localization)
	local v = if prompt then byPrompt[prompt] else nil
	if v then
		return { title = localization:Format(v.title), body = localization:Format(v.body) }
	end
	return {
		title = localization:Format("Feature.Denied.Denied.Header"),
		body = localization:Format("Feature.Denied.Denied.Body"),
	}
end

local function DialogContent(props)
	local tokens = useTokens()

	local localization = React.useMemo(function()
		return InExperienceLocales.Localization.new(LocalizationService.RobloxLocaleId)
	end, {})
	local copy = getCopy(props.prompt, localization)
	local title = copy.title
	local body = copy.body
	local text = localization:Format("Feature.Denied.Denied.Action")

	local state, setState = React.useState(Vector2.zero)
	local xLarge = tokens.Padding.XLarge
	local sum = xLarge + tokens.Padding.Medium
	local x = if state.X > 1 then state.X else 390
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

	local state2, setState2 = React.useState(false)
	React.useEffect(
		function()
			local flag = false
			local function markReady() -- 1 equivalent call inferred from this helper
				if not flag then
					setState2(true)
				end
			end
			local list = {
				{ font = fontFace, size = headingMedium.FontSize, text = title },
				{ font = fontFace2, size = bodyMedium.FontSize, text = body },
				{ font = fontFace3, size = labelMedium.FontSize, text = text },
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
			title,
			body,
			text,
			headingMedium.FontSize,
			bodyMedium.FontSize,
			labelMedium.FontSize,
		}
	)

	local surface_100 = tokens.Color.Surface.Surface_100
	local actionEmphasis = tokens.Color.ActionEmphasis

	local footer = React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, tokens.Size.Size_1000),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
	}, {
		OkButton = React.createElement("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = actionEmphasis.Background.Color3,
			BackgroundTransparency = if state2 then actionEmphasis.Background.Transparency else 1,
			AutoButtonColor = true,
			Text = text,
			TextColor3 = actionEmphasis.Foreground.Color3,
			TextTransparency = if state2 then 0 else 1,
			TextSize = labelMedium.FontSize,
			FontFace = fontFace3,
			BorderSizePixel = 0,
			[React.Event.Activated] = props.onAcknowledge,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, tokens.Radius.Medium) }),
		}),
	})

	return React.createElement(React.Fragment, nil, {
		Backdrop = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = tokens.Color.Common.Backdrop.Color3,
			BackgroundTransparency = if props.opaqueBackdrop then 0 else tokens.Color.Common.Backdrop.Transparency,
			BorderSizePixel = 0,
			ZIndex = 1,
			[React.Change.AbsoluteSize] = function(guiObject)
				setState(guiObject.AbsoluteSize)
			end,
		}),
		Card = React.createElement("Frame", {
			Size = UDim2.new(0, xOffset, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundColor3 = surface_100.Color3,

			BackgroundTransparency = if state2 then surface_100.Transparency else 1,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, tokens.Radius.Large) }),
			Stroke = React.createElement("UIStroke", {
				Color = tokens.Color.Stroke.Default.Color3,
				Transparency = if state2 then tokens.Color.Stroke.Default.Transparency else 1,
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
				Text = title,
				TextColor3 = tokens.Color.Content.Emphasis.Color3,
				TextTransparency = if state2 then 0 else 1,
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
				Text = body,
				TextColor3 = tokens.Color.Content.Default.Color3,
				TextTransparency = if state2 then 0 else 1,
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

local function DeniedChallengeView(props)
	local focusNavigationService = React.useMemo(function()
		return ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
	end, {})

	React.useEffect(function()
		return function()
			focusNavigationService:teardown()
		end
	end, { focusNavigationService })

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
										prompt = props.prompt,
										onAcknowledge = props.onAcknowledge,
										opaqueBackdrop = props.opaqueBackdrop,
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

return DeniedChallengeView