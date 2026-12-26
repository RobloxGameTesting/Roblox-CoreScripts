local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local LocalizationService = game:GetService("LocalizationService")
local GuiService = game:GetService("GuiService")

local Roact = require(parent3.Roact)

local RoactGamepad = require(parent3.RoactGamepad)
local Cryo = require(parent3.Cryo)

local UIBlox = require(parent3.UIBlox)
local withSelectionCursorProvider = UIBlox.App.SelectionImage.withSelectionCursorProvider
local CursorKind = UIBlox.App.SelectionImage.CursorKind
local Images = UIBlox.App.ImageSet.Images
local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local withStyle = UIBlox.Core.Style.withStyle
local useStyleMetadata = UIBlox.Core.Style.useStyleMetadata
local Foundation = require(parent3.Foundation)
local ColorMode = Foundation.Enums.ColorMode
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local RoactFitComponents = require(parent3.RoactFitComponents)
local FitFrameHorizontal = RoactFitComponents.FitFrameHorizontal
local FitTextLabel = RoactFitComponents.FitTextLabel
local FullscreenFrame = require(parent3.AppBlox).FullscreenFrame

local MultiTextLocalizer = require(parent2.Locale.MultiTextLocalizer)
local formatNumber = require(parent2.Utility.formatNumber)
local Animator = require(parent2.Generic.Animator)

local getEnableCompensatingScrollingFrame = require(parent2.Flags.getEnableCompensatingScrollingFrame)

local getUserInputEventData = require(parent2.Utility.getUserInputEventData)

local RobuxPackage = require(parent.RobuxPackage)
local FFlagBuyRobuxPageFitToViewport = require(parent2.Flags.FFlagBuyRobuxPageFitToViewport)

local extended = Roact.Component:extend(script.Name)

local iconscommongoldrobux = Images["icons/common/goldrobux"]
local iconslogoblock = Images["icons/logo/block"]
local xxlarges = {
	Images["icons/graphic/robuxcoin1_xxlarge"],
	Images["icons/graphic/robuxcoin2_xxlarge"],
	Images["icons/graphic/robuxcoin3_xxlarge"],
	Images["icons/graphic/robuxcoin4_xxlarge"],
	Images["icons/graphic/robuxcoin5_xxlarge"],
	Images["icons/graphic/robuxcoin6_xxlarge"],
}
local iconsnavigationclose = Images["icons/navigation/close"]

function extended:init()
	self.state = {
		selectedPackage = nil,
		showMessageBanner = false,
	}

	self.buttonRefs = RoactGamepad.createRefCache()
	self.scrollingFrameRef = Roact.createRef()
	if FFlagBuyRobuxPageFitToViewport then
		self.packageLayoutRef = Roact.createRef()
		self.canvasSize, self.setCanvasSize = Roact.createBinding(UDim2.new())
		function self.updateCanvasSize()
			local current = self.scrollingFrameRef.current
			local packageLayoutRefCurrent = self.packageLayoutRef.current
			if current and packageLayoutRefCurrent and current.AbsoluteSize.X > 0 then
				self.setCanvasSize(UDim2.fromScale(
					packageLayoutRefCurrent.AbsoluteContentSize.X / current.AbsoluteSize.X,
					0
				))
			end
		end
	end

	function self.getGamepadNextSelectionLeft(x)
		return x > 1 and self.buttonRefs[x - 1] or nil
	end

	function self.getGamepadNextSelectionRight(x)
		return x < #self.buttonRefs and self.buttonRefs[x + 1] or nil
	end

	function self.initSelectionChangedListener()
		if self.selectionListener ~= nil then
			self.selectionListener:Disconnect()
			self.selectionListener = nil
		end
		if self.selectionListener ~= nil then
			self.selectionListener:Disconnect()
			self.selectionListener = nil
		end

		self.selectionListener = GuiService:GetPropertyChangedSignal("SelectedCoreObject"):Connect(function()
			if
				self.state.selectedPackage == nil
				or GuiService.SelectedCoreObject == nil
				or self.state.selectedPackage ~= GuiService.SelectedCoreObject
			then
				self:setState({ selectedPackage = GuiService.SelectedCoreObject })
			end
		end)
	end
end

function extended:didMount()
	self.initSelectionChangedListener()
	if FFlagBuyRobuxPageFitToViewport and self.props.isConsoleSize then
		self.updateCanvasSize()
	end
end

function extended:didUpdate(p, _)
	local props = self.props

	if p.hasNativePurchaseSucceeded ~= props.hasNativePurchaseSucceeded and props.hasNativePurchaseSucceeded then
		self:setState({ showMessageBanner = true })
		task.delay(3, function()
			self:setState({ showMessageBanner = false })
		end)
	end
end

function extended:willUnmount()
	if self.selectionListener ~= nil then
		self.selectionListener:Disconnect()
		self.selectionListener = nil
	end
end

function extended:getScale(): number
	local props = self.props

	if props.isConsoleSize then
		return 1
	end
	return 0.65
end

function extended:render()
	return Roact.createElement(MultiTextLocalizer, {
		keys = {
			BannerText = { key = "IAPExperience.BuyRobux.Banner.Text" },
			BannerTitle = { key = "IAPExperience.BuyRobux.Banner.Title" },
			SuccessfulMessage = { key = "IAPExperience.BuyRobux.Alert.SuccessfulMessage" },
		},

		render = function(data)
			return withSelectionCursorProvider(function(callback)
				return self:renderWithLocale(data, callback)
			end)
		end,
	})
end

function extended:movePackageToAttentionArea(guiObject)
	if not getEnableCompensatingScrollingFrame() then
		return
	end

	local current = self.scrollingFrameRef.current
	if current == nil or guiObject == nil then
		return
	end
	local x = current.AbsoluteSize.X
	local v = 48 * self:getScale()

	if FFlagBuyRobuxPageFitToViewport and self.props.isConsoleSize then
		local x2 = guiObject.AbsolutePosition.X - current.AbsolutePosition.X - v
		local x3 = x2 + guiObject.AbsoluteSize.X + 2 * v
		local x4 = current.CanvasPosition.X
		if x2 < 0 then
			current.CanvasPosition = Vector2.new(x4 + x2, 0)
			self:reportScrollingFrameCompensationHappened()
		elseif x < x3 then
			current.CanvasPosition = Vector2.new(x4 + x3 - x, 0)
			self:reportScrollingFrameCompensationHappened()
		end
		return
	end

	local x2 = guiObject.AbsolutePosition.X - v
	if x2 < 0 then
		current.CanvasPosition = Vector2.new(x2, 0)
		self:reportScrollingFrameCompensationHappened()
		return
	end

	local x3 = guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X + v

	if x < x3 then
		current.CanvasPosition = Vector2.new(x2, 0)
		self:reportScrollingFrameCompensationHappened()
	end
end

function extended:reportScrollingFrameCompensationHappened()
	local props = self.props
	if not props.onAnalyticEvent then
		return
	end

	local userInputEventData = getUserInputEventData(props.analyticId, "", "BuyRobux", "ScrollingFrame", "Compensated")

	props.onAnalyticEvent("UserPurchaseFlow", userInputEventData)
end

function extended:renderWithLocale(data, callback)
	local props = self.props
	local isConsoleSize = FFlagBuyRobuxPageFitToViewport and props.isConsoleSize

	return withStyle(function(props2)
		local theme = props2.Theme
		local font = props2.Font

		local scrollingEnabled = props.robuxPackages ~= nil
		local len = if props.robuxPackages ~= nil then #props.robuxPackages else 6

		local textSize = 32 * self:getScale()

		local children = {
			LeadingPadding = not isConsoleSize and Roact.createElement("Frame", {
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				LayoutOrder = 0,
				Size = UDim2.new(0, 80 * self:getScale(), 0, 1),
			}),
			RobuxPackageChildren = Roact.createElement("UIListLayout", {
				[Roact.Ref] = if isConsoleSize then self.packageLayoutRef else nil,
				[Roact.Change.AbsoluteContentSize] = if isConsoleSize then self.updateCanvasSize else nil,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = if isConsoleSize then Enum.VerticalAlignment.Top else Enum.VerticalAlignment.Center,
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 16 * self:getScale()),
			}),
			TrailingPadding = not isConsoleSize and Roact.createElement("Frame", {
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				LayoutOrder = len + 1,
				Size = UDim2.new(0, 80 * self:getScale(), 0, 1),
			}),
		}

		for i = 1, len do
			children[i + 1] = Roact.createElement(RobuxPackage, {
				layoutOrder = i,
				scale = self:getScale(),
				fitToViewport = if isConsoleSize then true else nil,

				selected = self.state.selectedPackage ~= nil
					and self.state.selectedPackage == self.buttonRefs[i]:getValue(),

				packageId = if scrollingEnabled then props.robuxPackages[i].packageId else tostring(i),
				robuxAmount = if scrollingEnabled then props.robuxPackages[i].robuxAmount else nil,
				currencyAmountStr = if scrollingEnabled then props.robuxPackages[i].currencyAmountStr else nil,
				robuxMoreAmount = if scrollingEnabled then props.robuxPackages[i].robuxMoreAmount else nil,
				robuxImage = xxlarges[i],

				forwardRef = self.buttonRefs[i],

				nextSelectionLeft = self.getGamepadNextSelectionLeft(i),
				nextSelectionRight = self.getGamepadNextSelectionRight(i),

				onActivated = function(p: string?)
					props.robuxPackageActivated(p)
				end,
				onSelect = function(object)
					self:movePackageToAttentionArea(object:getValue())
				end,
				onHover = function(object, flag: boolean)
					if flag then
						if self.state.selectedPackage ~= object:getValue() then
							self:setState({ selectedPackage = object:getValue() })
						end
					else
						self:setState({ selectedPackage = "" })
					end
				end,
			})
		end

		local children2 = {
			BuyRobuxPageBackground = Roact.createElement("Frame", {
				BackgroundTransparency = 0,
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(1, 0, 1, 0),
				Visible = self.props.showBackground,
				ZIndex = 0,
			}, {
				BackgroundImage = Roact.createElement("ImageLabel", {
					BackgroundTransparency = 1,
					ImageTransparency = 0,
					Image = props.themeName == ColorMode.Dark
						and "rbxasset://textures/AvatarEditorImages/AvatarEditor.png"
						or "rbxasset://textures/AvatarEditorImages/AvatarEditor_LightTheme.png",
					Size = UDim2.new(1, 0, 1, 0),
				}),
				Backdrop = Roact.createElement("Frame", {
					BackgroundTransparency = if props.themeName == ColorMode.Dark then 0.5 else 0.7,
					BackgroundColor3 = Color3.new(0, 0, 0),
					Size = UDim2.new(1, 0, 1, 0),
				}),
			}),
			CloseButton = Roact.createElement(ImageSetButton, {
				Position = if isConsoleSize
					then UDim2.new(0, 48, 1, -36)
					else UDim2.new(0, 48 * self:getScale(), 0, 48 * self:getScale()),
				AnchorPoint = Vector2.new(0, 0),
				Size = UDim2.new(0, 36, 0, 36),

				Image = iconsnavigationclose,
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.7,
				BorderSizePixel = 0,

				SelectionImageObject = callback(CursorKind.RoundedRect),

				Visible = self.props.showCloseButton,

				[Roact.Event.Activated] = props.onPageClose,
			}, {
				UICorner = Roact.createElement("UICorner", {
					CornerRadius = UDim.new(0, 16 * self:getScale()),
				}),
			}),
			MessageBannerAnimator = Roact.createElement(Animator, {
				shouldAnimate = props.shouldAnimate,
				shouldShow = self.state.showMessageBanner,
				animateDown = true,
				ZIndex = 10,
				renderChildren = function()
					return Roact.createElement("Frame", {
						AnchorPoint = Vector2.new(0, 0),
						BackgroundTransparency = 0,

						BackgroundColor3 = if props.themeName == ColorMode.Dark
							then Color3.fromRGB(17, 18, 20)
							else Color3.fromRGB(198, 203, 206),

						Position = UDim2.fromOffset(48 * self:getScale(), 40 * self:getScale()),
						Size = UDim2.new(1, -96 * self:getScale(), 0, textSize * 2),
					}, {
						UICorner = Roact.createElement("UICorner", {
							CornerRadius = UDim.new(0, 16 * self:getScale()),
						}),
						Icon = Roact.createElement(ImageSetLabel, {
							AnchorPoint = Vector2.new(0, 0.5),
							BackgroundTransparency = 1,
							LayoutOrder = 1,

							Image = iconslogoblock,
							ImageColor3 = theme.TextEmphasis.Color,
							ImageTransparency = 0,

							Position = UDim2.fromOffset(24 * self:getScale(), textSize),
							Size = UDim2.fromOffset(36 * self:getScale(), 36 * self:getScale()),
						}),
						AlertMessage = Roact.createElement(FitTextLabel, {
							AnchorPoint = Vector2.new(0, 0.5),
							Position = UDim2.fromOffset(80 * self:getScale(), textSize),
							LayoutOrder = 2,

							width = FitTextLabel.Width.FitToText,
							Text = data.SuccessfulMessage,

							Font = font.Header1.Font,
							TextColor3 = theme.TextEmphasis.Color,
							TextTransparency = theme.TextEmphasis.Transparency,
							TextSize = textSize,
							TextXAlignment = Enum.TextXAlignment.Left,
							BackgroundTransparency = 1,
						}),
					})
				end,
			}),
			RobuxBalanceFrame = Roact.createElement(
				FitFrameHorizontal,
				{
					Position = if isConsoleSize
						then UDim2.new(0.95, 0, 1, -textSize)
						else UDim2.new(1, -96 * self:getScale(), 0, 48 * self:getScale()),
					AnchorPoint = Vector2.new(1, 0),

					height = UDim.new(0, textSize),
					contentPadding = UDim.new(0, 4),

					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					BackgroundTransparency = 1,
				},
				{
					Icon = Roact.createElement(ImageSetLabel, {
						LayoutOrder = 1,
						BackgroundTransparency = 1,
						Size = UDim2.fromOffset(
							textSize + 15 * self:getScale(),
							textSize + 15 * self:getScale()
						),
						Image = iconscommongoldrobux,
						ImageTransparency = 0,
					}),
					BalanceText = Roact.createElement(FitTextLabel, {
						LayoutOrder = 2,

						width = FitTextLabel.Width.FitToText,

						Text = if props.robuxBalance
							then formatNumber(LocalizationService.RobloxLocaleId, props.robuxBalance)
							else "",

						Font = font.Header1.Font,
						TextColor3 =
							if props.showBackground then Color3.fromRGB(255, 255, 255) else theme.TextEmphasis.Color,
						TextTransparency = theme.TextEmphasis.Transparency,
						TextSize = textSize,
						BackgroundTransparency = 1,
					}),
				}
			),
			BannerFrame = Roact.createElement(
				"Frame",
				{
					Position =
						if isConsoleSize then nil else UDim2.fromOffset(96 * self:getScale(), 146 * self:getScale()),
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = if isConsoleSize then 1 else nil,
					BackgroundTransparency = 1,
				},
				{
					UIPadding = isConsoleSize and Roact.createElement("UIPadding", {
						PaddingLeft = UDim.new(0.05, 0),
						PaddingRight = UDim.new(0.05, 0),
					}),
					Roact.createElement("UIListLayout", {
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 36 * self:getScale()),
					}),
					BannerTitle = Roact.createElement("TextLabel", {
						LayoutOrder = 1,
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, 0),

						AutomaticSize = Enum.AutomaticSize.Y,
						TextXAlignment = Enum.TextXAlignment.Left,
						FontFace = normalizeFontFace(props2.Tokens.Typography.HeadingLarge.Font),
						Text = data.BannerTitle,
						TextSize = 46 * self:getScale(),
						TextColor3 =
							if props.showBackground then Color3.fromRGB(255, 255, 255) else theme.TextEmphasis.Color,
					}),
					BannerText = Roact.createElement("TextLabel", {
						LayoutOrder = if isConsoleSize then 2 else 1,
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, 0),

						AutomaticSize = Enum.AutomaticSize.Y,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextWrapped = if isConsoleSize then true else nil,
						FontFace = normalizeFontFace(props2.Tokens.Typography.HeadingSmall.Font),
						Text = data.BannerText,
						TextSize = 38 * self:getScale(),
						TextColor3 =
							if props.showBackground then Color3.fromRGB(255, 255, 255) else theme.TextEmphasis.Color,
					}),
				}
			),
			RobuxPackageTilesFrame = Roact.createElement("ScrollingFrame", {
				Position = if isConsoleSize then nil else UDim2.new(0, 0, 0, 310 * self:getScale()),
				Size = if isConsoleSize then UDim2.fromScale(1, 0.85) else UDim2.new(1, 0, 0, 615 * self:getScale()),
				LayoutOrder = if isConsoleSize then 1 else nil,
				AutomaticSize = Enum.AutomaticSize.None,

				CanvasSize = if isConsoleSize then self.canvasSize else UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = if isConsoleSize then Enum.AutomaticSize.None else Enum.AutomaticSize.X,
				ScrollingEnabled = scrollingEnabled,
				ScrollingDirection = Enum.ScrollingDirection.X,
				ScrollBarImageTransparency = 1,
				ScrollBarThickness = 0,
				Selectable = false,
				BackgroundTransparency = 1,

				[Roact.Ref] = self.scrollingFrameRef,
				[Roact.Change.AbsoluteSize] = if isConsoleSize then self.updateCanvasSize else nil,
			}, children),
		}
		if isConsoleSize then
			children2.Content = Roact.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
			}, {
				BottomPadding = Roact.createElement("UIPadding", {
					PaddingBottom = UDim.new(0.07, 0),
				}),
				UIListLayout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 10),
				}),
				TopBar = Roact.createElement("Frame", {
					Size = UDim2.fromScale(1, 0.1),
					BackgroundTransparency = 1,
					LayoutOrder = 0,
				}, {
					CloseButton = children2.CloseButton,
					RobuxBalanceFrame = children2.RobuxBalanceFrame,
				}),
				BannerFrame = children2.BannerFrame,
				RobuxList = Roact.createElement("Frame", {
					Size = UDim2.fromScale(1, 0),
					LayoutOrder = 3,
					BackgroundTransparency = 1,
				}, {
					UIFlexItem = Roact.createElement("UIFlexItem", {
						FlexMode = Enum.UIFlexMode.Fill,
					}),
					UIListLayout = Roact.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					UIPadding = Roact.createElement("UIPadding", {
						PaddingLeft = UDim.new(0.05, 0),
						PaddingRight = UDim.new(0.05, 0),
					}),
					TopPadding = Roact.createElement("Frame", {
						Size = UDim2.fromScale(0, 0.1),
						LayoutOrder = 0,
						BackgroundTransparency = 1,
					}),
					RobuxPackageTilesFrame = children2.RobuxPackageTilesFrame,
				}),
			})
			children2.CloseButton = nil
			children2.RobuxBalanceFrame = nil
			children2.BannerFrame = nil
			children2.RobuxPackageTilesFrame = nil
		end

		return Roact.createElement(FullscreenFrame, {
			BackgroundColor3 = theme.BackgroundDefault.Color,
			BackgroundTransparency = 0,
		}, children2)
	end)
end

return function(p)
	local styleMetadata = useStyleMetadata()
	local themeName = styleMetadata.ThemeName

	return Roact.createElement(
		extended,
		Cryo.Dictionary.join(p, { themeName = themeName })
	)
end