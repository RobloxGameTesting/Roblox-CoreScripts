local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local result = require(AppChat.Logger):new(script.Name)

local types = require(AppChat.types)
local Cryo = require(parent.Cryo)
local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local ButtonStack = UIBlox.App.Button.ButtonStack
local enum = UIBlox.App.Button.Enum
local Label = require(AppChat.Components.Label.Label)
local useChatPagePadding = require(AppChat.Contexts.ChatPagePadding.useChatPagePadding)
local AppChatNetworking = require(parent.AppChatNetworking)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local FFlagAppChatLandingModalThemedBackground = require(AppChat.Flags.FFlagAppChatLandingModalThemedBackground)

local Images = UIBlox.App.ImageSet.Images
local iconsactionsfavoriteOn = Images["icons/actions/favoriteOn"]
local x = Foundation.Enums.IconName.X

local function fn(p)
	local style = useStyle()
	return React.createElement("TextButton", {
		Size = UDim2.new(1, 0, 0, 0),
		LayoutOrder = p.layoutOrder,
		FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
		BorderSizePixel = 0,
		Text = `<u>{p.content.text}</u>`,
		RichText = true,
		TextColor3 = style.Theme.TextDefault.Color,
		TextSize = style.Font.CaptionBody.RelativeSize * style.Font.BaseSize,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		[React.Event.Activated] = p.content.onActivated,
	})
end
local function fn2(p)
	local style = useStyle()
	return React.createElement("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		LayoutOrder = p.layoutOrder,
		FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
		BorderSizePixel = 0,
		Text = p.content.text,
		TextColor3 = style.Theme.TextDefault.Color,
		TextSize = style.Font.CaptionBody.RelativeSize * style.Font.BaseSize,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
	})
end

local dict = {
	[AppChatNetworking.Constants.ModalContentType.Link] = fn,
	[AppChatNetworking.Constants.ModalContentType.Text] = fn2,
}

local v = {
	titleText = "",
	bodyText = "",
	actionText = "",
	additionalContent = {},
	buttonType = enum.ButtonType.PrimarySystem,
	paddingX = 12,
	hideActionButton = false,

	onActivated = function() end,
	onDismissed = function() end,
}

local function fn3(p, ref)
	local joined = Cryo.Dictionary.join(v, p)
	local style = useStyle()
	local joinedStyle = joined.style or style
	local chatPagePadding = useChatPagePadding()

	local size_200 = joinedStyle.Tokens.Size.Size_200
	local size_1000 = joinedStyle.Tokens.Size.Size_1000
	local tokens = Foundation.Hooks.useTokens()
	local size_600 = tokens.Size.Size_600

	local children, v2 = React.useMemo(function()
		local mapped = Cryo.Dictionary.map(joined.additionalContent, function(content, index: number)
			local entry = dict[content.type]
			local layoutOrder = index + 2

			local element
			if entry then
				element = React.createElement(entry, {
					layoutOrder = layoutOrder,
					content = content,
				})
			end

			if element then
				return element, `additionalContent_{index}`
			end
			result:warning(`Unsupported additional content type: {content.type}`)

			return nil, nil
		end)
		return mapped, not Cryo.isEmpty(mapped)
	end, { joined.additionalContent })

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		LayoutOrder = joined.LayoutOrder,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ref = ref,
	}, {
		ContentPadding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, size_200),
			PaddingBottom = UDim.new(0, size_200),
			PaddingLeft = UDim.new(0, chatPagePadding.left),
			PaddingRight = UDim.new(0, chatPagePadding.right),
		}),
		Content = React.createElement("Frame", {
			BackgroundTransparency = if FFlagAppChatLandingModalThemedBackground
				then joinedStyle.Theme.BackgroundUIDefault.Transparency
				else joinedStyle.Theme.SystemPrimaryContent.Transparency,
			BackgroundColor3 = if FFlagAppChatLandingModalThemedBackground
				then joinedStyle.Theme.BackgroundUIDefault.Color
				else joinedStyle.Theme.SystemPrimaryContent.Color,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, {
			Layout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, size_200 * 2),
			}),
			UICorner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, joinedStyle.Tokens.Radius.Medium),
			}),
			UIStroke = React.createElement("UIStroke", {
				Thickness = joinedStyle.Tokens.Stroke.Standard,
				Color = joinedStyle.Theme.Divider.Color,
				Transparency = joinedStyle.Theme.Divider.Transparency,
			}),
			ContentPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, size_200),
				PaddingBottom = UDim.new(0, size_200),
				PaddingLeft = UDim.new(0, size_200),
				PaddingRight = UDim.new(0, size_200),
			}),
			IconAndTextFrame = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
			}, {
				HorizontalLayout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					Padding = UDim.new(0, size_200),
				}),
				TextFrame = React.createElement("Frame", {
					Size = UDim2.new(1, -size_600 - size_200, 0, 0),
					BackgroundTransparency = 1,
					LayoutOrder = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
				}, {
					Layout = React.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Vertical,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, size_200),
					}),
					LabelAndTextFrame = React.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, 0),
						BackgroundTransparency = 1,
						LayoutOrder = 1,
						AutomaticSize = Enum.AutomaticSize.Y,
					}, {
						Layout = React.createElement("UIListLayout", {
							SortOrder = Enum.SortOrder.LayoutOrder,
							FillDirection = Enum.FillDirection.Horizontal,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							Padding = UDim.new(0, size_200),
						}),
						TitleLabelWithIcon = if joined.titleLabelText
							then React.createElement(Label, {
								bodyText = joined.titleLabelText,
								iconImage = iconsactionsfavoriteOn,
								layoutOrder = 1,
							})
							else nil,
						TitleTextLabel = React.createElement("TextLabel", {
							Size = UDim2.new(1, 0, 0, 0),
							LayoutOrder = 2,
							FontFace = normalizeFontFace(tokens.Typography.HeadingLarge.Font),
							BorderSizePixel = 0,
							Text = joined.titleText,
							TextColor3 = joinedStyle.Theme.TextEmphasis.Color,
							TextSize = joinedStyle.Font.Header2.RelativeSize * joinedStyle.Font.BaseSize,
							TextWrapped = true,
							TextXAlignment = Enum.TextXAlignment.Left,
							BackgroundTransparency = 1,
							AutomaticSize = Enum.AutomaticSize.Y,
						}, {
							UIFlexItem = React.createElement("UIFlexItem", {
								FlexMode = Enum.UIFlexMode.Fill,
							}),
						}),
					}),
					BodyTextLabel = React.createElement("TextLabel", {
						Size = UDim2.new(1, 0, 0, 0),
						LayoutOrder = 2,
						FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
						BorderSizePixel = 0,
						Text = joined.bodyText,
						TextColor3 = joinedStyle.Theme.TextDefault.Color,
						TextSize = joinedStyle.Font.CaptionBody.RelativeSize * joinedStyle.Font.BaseSize,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						BackgroundTransparency = 1,
						AutomaticSize = Enum.AutomaticSize.Y,
					}),
					AdditionalContent = if v2 then React.createElement(React.Fragment, {}, children) else nil,
				}),

				ImageIcon = React.createElement(Foundation.View, {
					onActivated = joined.onDismissed,
					LayoutOrder = 2,
					tag = "auto-xy x-default-transparent radius-xsmall",
				}, {
					Icon = React.createElement(Foundation.Icon, {
						size = size_600,
						name = x,
					}),
				}),
			}),
			Buttons = if joined.hideActionButton
				then nil
				else React.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 2,
					Size = UDim2.new(1, 0, 0, size_1000),
				}, {
					ButtonStack = React.createElement(ButtonStack, {
						forcedFillDirection = Enum.FillDirection.Horizontal,
						buttons = {
							{
								buttonType = joined.buttonType,
								props = {
									onActivated = joined.onActivated,
									text = joined.actionText,
								},
							},
						},
					}),
				}),
		}),
	})
end

return React.forwardRef(fn3)