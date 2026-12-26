local UserInputService = game:GetService("UserInputService")
local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local withStyle = UIBlox.Style.withStyle
local withSelectionCursorProvider = UIBlox.App.SelectionImage.withSelectionCursorProvider
local CursorKind = UIBlox.App.SelectionImage.CursorKind
local LoadableImage = UIBlox.App.Loading.LoadableImage
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useTokens = Foundation.Hooks.useTokens

local function SduiSearchAutocompleteSuggestion(data)
	local tokens = useTokens()
	local isRich = data.isRich == true
	local flag = (data.layoutOrder or 1) > 1
	local size_ = if isRich then tokens.Size.Size_1600 else tokens.Size.Size_1400
	local size_1100 = tokens.Size.Size_1100
	local size_900 = tokens.Size.Size_900
	local size_600 = tokens.Size.Size_600
	local state, setState = React.useState(false)
	local localization = useLocalization({ category = "Feature.GameBadges.Label.Experience" })

	React.useEffect(function()
		if not state then
			return
		end
		local inputEndedConnection = UserInputService.InputEnded:Connect(function()
			setState(false)
		end)
		return function()
			inputEndedConnection:Disconnect()
		end
	end, { state })

	local function onInputBegan(_, input)
		if
			(
				input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
			)
			and input.UserInputState == Enum.UserInputState.Begin
		then
			setState(true)
		end
	end

	return withSelectionCursorProvider(function(callback)
		return withStyle(function(props)
			return React.createElement("ImageButton", {
				Image = "",
				BackgroundColor3 =
					if state then props.Theme.BackgroundOnPress.Color else props.Theme.BackgroundDefault.Color,
				BackgroundTransparency = if state then props.Theme.BackgroundOnPress.Transparency else 1,
				AutoButtonColor = false,
				BorderSizePixel = 0,
				ClipsDescendants = false,
				Size = UDim2.new(1, 0, 0, size_),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = data.layoutOrder,
				Selectable = true,
				Active = true,
				SelectionImageObject = callback(CursorKind.RoundedRectNoInset),
				[React.Event.Activated] = function()
					if data.onActivated then
						data.onActivated()
					end
				end,
				[React.Event.InputBegan] = onInputBegan,
				[React.Event.InputEnded] = function()
					setState(false)
				end,
				[React.Tag] = "data-testid=--sdui-autocomplete-suggestion",
			}, {
				Divider = if flag
					then React.createElement("Frame", {
						BackgroundColor3 = props.Theme.Divider.Color,
						BackgroundTransparency = props.Theme.Divider.Transparency,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, tokens.Stroke.Standard),
						[React.Tag] = "data-testid=--sdui-autocomplete-divider",
					})
					else nil,

				Container = React.createElement("Frame", {
					Position = if flag then UDim2.fromOffset(0, tokens.Stroke.Standard) else nil,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					[React.Tag] = "data-testid=--sdui-autocomplete-container",
				}, {
					Layout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 9),
					}),
					LeftSpacing = React.createElement("Frame", {
						Size = UDim2.new(0, 0, 0, size_),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						LayoutOrder = 1,
					}),
					SearchIcon = React.createElement(Foundation.Icon, {
						name = "magnifying-glass",
						size = size_600,
						style = {
							Color3 = props.Theme.IconDefault.Color,
							Transparency = props.Theme.IconDefault.Transparency,
						},
						LayoutOrder = 2,
						testId = "--sdui-autocomplete-search-icon",
					}),
					Content = React.createElement("Frame", {
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Size = UDim2.new(
							1,
							-(size_600 + size_1100 + 36 + tokens.Padding.Small),
							1,
							0
						),
						LayoutOrder = 3,
					}, {
						Layout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Vertical,
							SortOrder = Enum.SortOrder.LayoutOrder,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							Padding = UDim.new(0, 5),
						}),
						Title = React.createElement("TextLabel", {
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							LayoutOrder = 1,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
							Text = data.title,
							FontFace = normalizeFontFace(props.Tokens.Typography.BodyLarge.Font),
							TextSize = props.Font.BaseSize * props.Font.Body.RelativeSize,
							TextColor3 = props.Theme.TextDefault.Color,
							TextTransparency = props.Theme.TextDefault.Transparency,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextYAlignment = Enum.TextYAlignment.Top,
							TextWrapped = true,
							[React.Tag] = "data-testid=--sdui-autocomplete-title",
						}),
						Category = if isRich
							then React.createElement("TextLabel", {
								BackgroundTransparency = 1,
								BorderSizePixel = 0,
								LayoutOrder = 2,
								Size = UDim2.new(1, 0, 0, 0),
								AutomaticSize = Enum.AutomaticSize.Y,
								Text = localization.category,
								FontFace = normalizeFontFace(props.Tokens.Typography.BodySmall.Font),
								TextSize = props.Font.BaseSize * props.Font.CaptionBody.RelativeSize,
								TextColor3 = props.Theme.TextMuted.Color,
								TextTransparency = props.Theme.TextMuted.Transparency,
								TextXAlignment = Enum.TextXAlignment.Left,
								TextYAlignment = Enum.TextYAlignment.Top,
								TextWrapped = true,
								[React.Tag] = "data-testid=--sdui-autocomplete-category",
							})
							else nil,
					}),

					RichIcon = if isRich and data.richIcon ~= nil
						then React.createElement("Frame", {
							Size = UDim2.fromOffset(size_1100, size_1100),
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							LayoutOrder = 4,
							[React.Tag] = "data-testid=--sdui-autocomplete-rich-icon-container",
						}, {
							Shadow = React.createElement("Frame", {
								Size = UDim2.fromOffset(size_900, size_900),
								Position = UDim2.fromOffset(tokens.Size.Size_200, 0),
								BorderSizePixel = 0,
								BackgroundColor3 = props.Theme.BackgroundOnHover.Color,
								BackgroundTransparency = props.Theme.BackgroundOnHover.Transparency,
								ZIndex = 10,
							}),
							Border = React.createElement("Frame", {
								Size = UDim2.fromOffset(size_900, size_900),
								Position = UDim2.fromOffset(tokens.Size.Size_50, tokens.Size.Size_150),
								BorderSizePixel = 0,
								BackgroundColor3 = props.Theme.BackgroundDefault.Color,
								BackgroundTransparency = props.Theme.BackgroundDefault.Transparency,
								ZIndex = 11,
							}),
							GameIcon = React.createElement(LoadableImage, {
								Size = UDim2.fromOffset(size_900, size_900),
								Position = UDim2.fromOffset(0, tokens.Size.Size_200),
								BackgroundTransparency = 1,
								Image = data.richIcon,
								useShimmerAnimationWhileLoading = true,
								ZIndex = 12,
							}),
						})
						else nil,
				}),
			})
		end)
	end)
end

return React.memo(SduiSearchAutocompleteSuggestion)