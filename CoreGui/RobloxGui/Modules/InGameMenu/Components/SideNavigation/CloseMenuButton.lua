local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local t = InGameMenuDependencies.t
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local Cryo = InGameMenuDependencies.Cryo
local Foundation = require(CorePackages.Packages.Foundation)
local FFlagCoreUiMigrateUIBloxToFoundation = require(CorePackages.Workspace.Packages.SharedFlags).FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind

local Package = script.Parent.Parent.Parent

local Assets = require(Package.Resources.Assets)
local GlobalConfig = require(Package.GlobalConfig)

local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton

local Image = Foundation.Image
local ControlState = Foundation.Enums.ControlState

local strictInterface = t.strictInterface({
	AnchorPoint = t.optional(t.Vector2),
	Position = t.optional(t.UDim2),
	layoutOrder = t.optional(t.integer),

	onActivated = t.callback,
	onSelectionGained = t.optional(t.callback),
	onSelectionLost = t.optional(t.callback),
	forwardRef = t.optional(t.table),
})

local function isSelectedState(p): boolean -- 1 equivalent call inferred from this helper
	return p == ControlState.Selected or p == ControlState.SelectedPressed
end

local v2

if FFlagCoreUiMigrateUIBloxToFoundation then
	v2 = Roact.Component:extend("CloseMenuButton")

	function v2:init()
		self.wasSelected = false
	end

	function v2:render()
		local props = self.props
		return fn(function(callback)
			if GlobalConfig.propValidation then
				assert(strictInterface(props))
			end

			return Roact.createElement(Image, {
				AnchorPoint = props.AnchorPoint,
				Position = props.Position,
				Size = UDim2.new(0, 32, 0, 32),
				backgroundStyle = { Transparency = 1 },
				LayoutOrder = props.layoutOrder,
				Image = Assets.Images.CloseButton,
				selection = { SelectionImageObject = callback(v.RoundedRect) },
				onActivated = props.onActivated,
				onStateChanged = function(p)
					local selectedState = isSelectedState(p) -- inferred equivalent call
					if selectedState and not self.wasSelected then
						if props.onSelectionGained then
							props.onSelectionGained()
						end
					elseif not selectedState and self.wasSelected and props.onSelectionLost then
						props.onSelectionLost()
					end

					self.wasSelected = selectedState
				end,
				ref = props.forwardRef,
			})
		end)
	end
else
	v2 = function(props)
		return fn(function(callback)
			if GlobalConfig.propValidation then
				assert(strictInterface(props))
			end

			return Roact.createElement(ImageSetButton, {
				AnchorPoint = props.AnchorPoint,
				BackgroundTransparency = 1,
				Image = Assets.Images.CloseButton,
				Position = props.Position,
				Size = UDim2.new(0, 32, 0, 32),
				LayoutOrder = props.layoutOrder,
				SelectionImageObject = callback(v.RoundedRect),

				[Roact.Event.Activated] = props.onActivated,
				[Roact.Event.SelectionGained] = props.onSelectionGained,
				[Roact.Event.SelectionLost] = props.onSelectionLost,
				[Roact.Ref] = props.forwardRef,
			})
		end)
	end
end

return Roact.forwardRef(function(p, forwardRef)
	return Roact.createElement(
		v2,
		Cryo.Dictionary.join(p, { forwardRef = forwardRef })
	)
end)