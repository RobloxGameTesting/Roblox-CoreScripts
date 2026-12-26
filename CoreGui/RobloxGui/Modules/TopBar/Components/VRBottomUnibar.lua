local CorePackages = game:GetService("CorePackages")

local Foundation = require(CorePackages.Packages.Foundation)
local React = require(CorePackages.Packages.React)
local VrSpatialUi = require(CorePackages.Workspace.Packages.VrSpatialUi)
local PanelType = VrSpatialUi.Constants.PanelType
local Panel3DInSpatialUI = VrSpatialUi.Panel3DInSpatialUI
local Package = script.Parent.Parent.Parent
local Unibar = require(Package.Chrome.ChromeShared.Unibar)
local MenuIcon = require(Package.TopBar.Components.Presentation.MenuIcon)
local ComponentsV2MenuIcon = require(Package.TopBar.ComponentsV2.MenuIcon)
local useSelector = require(CorePackages.Workspace.Packages.RoactUtils).Hooks.RoactRodux.useSelector

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeKeepOutAreas = CoreGuiCommon.Flags.FFlagTopBarSignalizeKeepOutAreas

local InExperienceTopBar = require(CorePackages.Workspace.Packages.InExperienceTopBar)
local ExperienceAgeRatingBadge = require(CorePackages.Workspace.Packages.InExperienceTopBar.ExperienceAgeRatingBadge)
local FFlagExperienceAgeRatingBadge = InExperienceTopBar.Flags.FFlagExperienceAgeRatingBadge

local FFlagTopBarRefactor = InExperienceTopBar.Flags.FFlagTopBarRefactor

local function MenuIconWrapper(props)
	local keepOutAreasStore
	if FFlagTopBarSignalizeKeepOutAreas then
		keepOutAreasStore = CoreGuiCommon.Stores.GetKeepOutAreasStore(false)
	end

	local result = useSelector(function(p)
		return if p and p.displayOptions then p.displayOptions.menuOpen else false
	end)

	local iconScale = if result then 1.5 else 1

	if FFlagTopBarRefactor then
		return (React.createElement(ComponentsV2MenuIcon, {
			showBadgeOver12 = props.showBadgeOver12,
		}))
	end
	return (React.createElement(MenuIcon, {
		layout = props.layout,
		iconScale = iconScale,
		showBadgeOver12 = props.showBadgeOver12,
		onAreaChanged = if FFlagTopBarSignalizeKeepOutAreas then keepOutAreasStore.setKeepOutArea else nil,
	}))
end

local function VRBottomUnibar(props)
	local showBadgeOver12 = FFlagExperienceAgeRatingBadge and props.showBadgeOver12 == true
	local state
	local callback
	if FFlagExperienceAgeRatingBadge then
		local setState
		state, setState = React.useBinding(true)
		callback = React.useCallback(function(guiObject)
			setState(guiObject.GroupTransparency < 1)
		end, { setState })
	end
	if not Panel3DInSpatialUI then
		return nil
	end
	return React.createElement(Panel3DInSpatialUI, {
		panelType = PanelType.BottomBar,
		keepVisibleWhenTopBarHidden = if FFlagExperienceAgeRatingBadge then showBadgeOver12 else nil,
		controlsVisible = if FFlagExperienceAgeRatingBadge then state else nil,
		renderFunction = function(vector2: Vector2)
			local controls = React.createElement(
				FFlagExperienceAgeRatingBadge and "CanvasGroup" or "Frame",
				{
					Name = FFlagExperienceAgeRatingBadge and "AnimatablePanelManagedContent" or nil,
					Visible = if FFlagExperienceAgeRatingBadge then state else nil,
					[React.Change.GroupTransparency] = callback,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = if FFlagExperienceAgeRatingBadge then UDim2.fromOffset(0, vector2.Y)
						elseif FFlagTopBarRefactor then UDim2.new(1, 0, 0, 0)
						else UDim2.new(1, 0, 1, 0),
					AutomaticSize = if FFlagExperienceAgeRatingBadge then Enum.AutomaticSize.X
						elseif FFlagTopBarRefactor then Enum.AutomaticSize.Y
						else nil,
				},
				{
					ListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 8),
					}),
					MenuIconFrame = if FFlagTopBarRefactor
						then React.createElement(Foundation.View, {
							Size = UDim2.new(0, 0, 1, 0),
							AutomaticSize = Enum.AutomaticSize.X,
							aspectRatio = {
								AspectRatio = 1,
								AspectType = Enum.AspectType.ScaleWithParentSize,
								DominantAxis = Enum.DominantAxis.Height,
							},
						}, {
							MenuIcon = React.createElement(MenuIconWrapper, {
								layout = 1,
								showBadgeOver12 = props.showBadgeOver12 and not showBadgeOver12,
							}),
						})
						else React.createElement("Frame", {
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							Size = UDim2.new(0, 0, 1, 0),
							AutomaticSize = Enum.AutomaticSize.X,
						}, {
							MenuIcon = React.createElement(MenuIconWrapper, {
								layout = 1,
								showBadgeOver12 = props.showBadgeOver12 and not showBadgeOver12,
							}),
						}),
					UnibarFrame = React.createElement("Frame", {
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Size = UDim2.new(0, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.XY,
					}, {
						Unibar = React.createElement(Unibar, {
							layoutOrder = 1,
							onAreaChanged = function() end,
							onMinWidthChanged = function() end,
						}),
					}),
				}
			)
			if not FFlagExperienceAgeRatingBadge then
				return controls
			end

			return React.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 8),
				}),
				Controls = controls,
				AgeRating = if showBadgeOver12
					then React.createElement(ExperienceAgeRatingBadge, {
						universeId = tostring(game.GameId),
						layoutOrder = 1,
					})
					else nil,
			})
		end,

		requireCanvasGroup = not FFlagExperienceAgeRatingBadge,
	})
end

return React.memo(VRBottomUnibar)