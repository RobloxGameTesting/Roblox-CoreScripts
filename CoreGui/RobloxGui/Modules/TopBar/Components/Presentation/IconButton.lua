local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")

local Signals = require(CorePackages.Packages.Signals)
local Display = require(CorePackages.Workspace.Packages.Display)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagAddUILessMode = SharedFlags.FFlagAddUILessMode
local FIntAddUILessModeVariant = SharedFlags.FIntAddUILessModeVariant

local Roact = require(CorePackages.Packages.Roact)
local React = require(CorePackages.Packages.React)

local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Cryo = require(CorePackages.Packages.Cryo)

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local withStyle = UIBlox.Core.Style.withStyle
local Interactable = UIBlox.Core.Control.Interactable
local ControlState = UIBlox.Core.Control.Enum.ControlState
local Images = UIBlox.App.ImageSet.Images
local withSelectionCursorProvider = UIBlox.App.SelectionImage.withSelectionCursorProvider
local CursorKind = UIBlox.App.SelectionImage.CursorKind
local ReactOtter = require(CorePackages.Packages.ReactOtter)

local Foundation = require(CorePackages.Packages.Foundation)
local withCursor = Foundation.Hooks.withCursor
local SkinToneCircle = Foundation.Enums.CursorType.SkinToneCircle

local parent = script.Parent.Parent.Parent

local FlashingDot = require(script.Parent.FlashingDot)
local FlashingDotV2 = require(script.Parent.FlashingDotV2)
local GetFFlagFlashingDotUseAsyncInit = require(CoreGui.RobloxGui.Modules.Flags.GetFFlagFlashingDotUseAsyncInit)
local enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled()
local isNewTiltIconEnabled = require(CoreGui.RobloxGui.Modules.isNewTiltIconEnabled)
local Constants = require(script.Parent.Parent.Parent.Constants)

local IconButton = Roact.PureComponent:extend("IconButton")

local component_assetscircle_17 = Images["component_assets/circle_17"]

IconButton.validateProps = t.strictInterface({
	icon = t.union(t.string, t.table),
	iconSize = t.union(t.number, t.UDim2, t.table),
	enableFlashingDot = t.optional(t.boolean),
	useIconScaleAnimation = t.optional(t.boolean),
	onActivated = t.callback,
	onHover = t.optional(t.callback),
	onHoverEnd = t.optional(t.callback),
	backgroundTransparency = t.optional(t.number),
	backgroundColor3 = t.optional(t.Color3),
	backgroundCornerRadius = t.optional(t.UDim),
	forwardRef = t.optional(t.any),
	onSelectionChanged = if enabled and FFlagEnableConsoleExpControls then t.optional(t.callback) else nil,
	nextSelectionRightRef = if enabled and FFlagEnableConsoleExpControls then t.optional(t.any) else nil,
	modal = if FFlagAddUILessMode and FIntAddUILessModeVariant == 2 then t.optional(t.boolean) else nil,
	[Roact.Change.AbsoluteSize] = t.optional(t.callback),
	[Roact.Change.AbsolutePosition] = t.optional(t.callback),
})

function AnimatedScaleIcon(props)
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(props.iconSize)

	React.useEffect(function()
		fn(ReactOtter.spring(props.iconSize, {
			dampingRatio = 1,
			frequency = 20 / 7,
		}))
		return function() end
	end, { props.iconSize })

	return Roact.createElement(ImageSetLabel, {
		Size = animatedBinding:map(function(value)
			return UDim2.fromOffset(value, value)
		end),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = props.icon,
		ImageColor3 = props.style.Theme.IconEmphasis.Color,
		ImageTransparency = props.style.Theme.IconEmphasis.Transparency,
		ZIndex = 1,
	})
end

function IconButton:init()
	self:setState({ controlState = ControlState.Default })

	function self.controlStateUpdated(p, controlState)
		if self.props.onHover and controlState == ControlState.Hover then
			self.props.onHover()
		elseif self.props.onHoverEnd and p == ControlState.Hover and controlState ~= ControlState.Hover then
			self.props.onHoverEnd()
		end
		self:setState({ controlState = controlState })
	end
	self.disposeUiScaleEffect = Signals.createEffect(function(p)
		local displayStore = Display.GetDisplayStore(p)
		self:setState({ UiScale = displayStore.getUIScale(p) })
	end)
end

function IconButton:render()
	if enabled then
		return withCursor(function(p)
			return self:renderWithCursor(p)
		end)
	end
	return withSelectionCursorProvider(function(p)
		return self:renderWithCursor(p)
	end)
end

function IconButton:renderWithCursor(p)
	local backgroundColor3 = not isNewTiltIconEnabled() and self.props.backgroundColor3
	local product = Constants.TopBarButtonHeight * self.state.UiScale
	return withStyle(function(style)
		local v = {
			Color = Color3.new(1, 1, 1),
			Transparency = 1,
		}

		if self.state.controlState == ControlState.Pressed then
			v = style.Theme.BackgroundOnPress
		elseif self.state.controlState == ControlState.Hover then
			v = style.Theme.BackgroundOnHover
		end

		return Roact.createElement(Interactable, {
			onStateChanged = self.controlStateUpdated,
			ZIndex = 1,
			Modal = if FFlagAddUILessMode and FIntAddUILessModeVariant == 2 then self.props.modal else nil,
			BackgroundTransparency = if isNewTiltIconEnabled()
				then style.Theme.BackgroundUIContrast.Transparency * style.Settings.PreferredTransparency
				else 1,

			Position = UDim2.fromScale(0, if isNewTiltIconEnabled() then 0.5 else 1),
			AnchorPoint = Vector2.new(0, if isNewTiltIconEnabled() then 0.5 else 1),
			Size = UDim2.fromOffset(product, product),
			Image = not isNewTiltIconEnabled() and "rbxasset://textures/ui/TopBar/iconBase.png" or nil,
			BackgroundColor3 = style.Theme.BackgroundUIContrast.Color,
			SelectionImageObject = if isNewTiltIconEnabled() then p.getCursor(SkinToneCircle) else nil,

			NextSelectionRight =
				if enabled and FFlagEnableConsoleExpControls then self.props.nextSelectionRightRef else nil,
			[Roact.Event.Activated] = self.props.onActivated,
			[Roact.Event.SelectionChanged] =
				if enabled and FFlagEnableConsoleExpControls then self.props.onSelectionChanged else nil,
			[Roact.Ref] = self.props.forwardRef,
		}, {
			UICorner = isNewTiltIconEnabled() and Roact.createElement("UICorner", {
				CornerRadius = UDim.new(1, 0),
			})
				or nil,

			BackgroundFrame = if backgroundColor3
				then Roact.createElement("Frame", {
					Size = self.props.iconSize,
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BorderSizePixel = 0,
					BackgroundTransparency = self.props.backgroundTransparency,
					BackgroundColor3 = self.props.backgroundColor3,
					ZIndex = 0,
				}, {
					UICorner = if self.props.backgroundCornerRadius
						then Roact.createElement("UICorner", {
							CornerRadius = self.props.backgroundCornerRadius,
						})
						else nil,
				})
				else nil,

			Icon = not self.props.useIconScaleAnimation and Roact.createElement(ImageSetLabel, {
				Size = if typeof(self.props.iconSize) ~= "number"
					then self.props.iconSize
					else UDim2.fromOffset(self.props.iconSize, self.props.iconSize),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = self.props.icon,
				ImageColor3 = style.Theme.IconEmphasis.Color,
				ImageTransparency = style.Theme.IconEmphasis.Transparency,
				ZIndex = 1,
			}),

			ScalingIcon = self.props.useIconScaleAnimation and Roact.createElement(AnimatedScaleIcon, {
				icon = self.props.icon,
				iconSize = self.props.iconSize,
				style = style,
			}),

			FlashingDot = if self.props.enableFlashingDot
				then Roact.createElement(if GetFFlagFlashingDotUseAsyncInit() then FlashingDotV2 else FlashingDot)
				else nil,

			StateOverlayRound = isNewTiltIconEnabled() and Roact.createElement("Frame", {
				BackgroundTransparency = v.Transparency,
				BackgroundColor3 = v.Color,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
			}, {
				UICorner = isNewTiltIconEnabled() and Roact.createElement("UICorner", {
					CornerRadius = UDim.new(1, 0),
				})
					or nil,
			}) or nil,

			StateOverlay = not isNewTiltIconEnabled() and Roact.createElement(ImageSetLabel, {
				BackgroundTransparency = 1,

				Image = component_assetscircle_17,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(8, 8, 8, 8),

				ImageColor3 = v.Color,
				ImageTransparency = v.Transparency,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
			}) or nil,
		})
	end)
end

function IconButton:willUnmount()
	if self.disposeUiScaleEffect then
		self.disposeUiScaleEffect()
	end
end
return Roact.forwardRef(function(p, forwardRef)
	return Roact.createElement(
		IconButton,
		Cryo.Dictionary.join(p, { forwardRef = forwardRef })
	)
end)