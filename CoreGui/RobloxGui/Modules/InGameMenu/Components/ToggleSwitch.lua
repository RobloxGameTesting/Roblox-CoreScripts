local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local Otter = InGameMenuDependencies.Otter
local t = InGameMenuDependencies.t

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle
local Foundation = require(CorePackages.Packages.Foundation)
local FFlagCoreUiMigrateUIBloxToFoundation = require(CorePackages.Workspace.Packages.SharedFlags).FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind

local parent = script.Parent.Parent

local divideTransparency = require(parent.Utility.divideTransparency)

local AssetImage = require(script.Parent.AssetImage)

local udim = UDim2.new(0, -3, 0.5, 0)
local udim_2 = UDim2.new(1, -39, 0.5, 0)
local v2 = { frequency = 4 }

local ToggleSwitch = Roact.PureComponent:extend("ToggleSwitch")
ToggleSwitch.validateProps = t.strictInterface({
	checked = t.boolean,
	onToggled = t.callback,
	disabled = t.optional(t.boolean),
	buttonRef = t.optional(t.union(t.callback, t.table)),

	AnchorPoint = t.optional(t.Vector2),
	LayoutOrder = t.optional(t.integer),
	Position = t.optional(t.UDim2),
	NextSelectionUp = t.optional(t.union(t.Instance, t.table)),
	onSelectionLost = t.optional(t.callback),
	onSelectionGained = t.optional(t.callback),
})

function ToggleSwitch:init()
	local v = if self.props.checked then 1 else 0
	self.progress, self.setProgress = Roact.createBinding(v)

	self.fillTransparency = self.progress:map(function(value)
		return divideTransparency(1 - value, if self.props.disabled then 4 else 1)
	end)

	self.knobPosition = self.progress:map(function(alpha)
		return udim:lerp(udim_2, alpha)
	end)

	self.motor = Otter.createSingleMotor(v)
	self.motor:onStep(self.setProgress)
end

function ToggleSwitch:renderWithSelectionCursor(callback)
	return withFoundationOrUIBloxStyle(function(p)
		return {
			Theme = {
				SecondaryDefault = {
					Color = p.Color.Extended.White.White_70.Color3,
					Transparency = p.Color.Extended.White.White_70.Transparency,
				},
				Success = { Color = p.Color.System.Success.Color3, Transparency = p.Color.System.Success.Transparency },
			},
		}
	end, function(p)
		return Roact.createElement(AssetImage.Button, {
			Size = UDim2.new(0, 60, 0, 36),
			BackgroundTransparency = 1,
			Position = self.props.Position,
			LayoutOrder = self.props.LayoutOrder,
			imageKey = "ToggleOutline",
			AnchorPoint = self.props.AnchorPoint,
			ImageColor3 = p.Theme.SecondaryDefault.Color,
			ImageTransparency = divideTransparency(
				p.Theme.SecondaryDefault.Transparency,
				if self.props.disabled then 4 else 1
			),
			NextSelectionUp = self.props.NextSelectionUp,
			[Roact.Event.Activated] = self.props.onToggled,
			[Roact.Ref] = self.props.buttonRef,
			[Roact.Event.SelectionLost] = self.props.onSelectionLost,
			[Roact.Event.SelectionGained] = self.props.onSelectionGained,
			SelectionImageObject = callback(v.Toggle),
		}, {
			Fill = Roact.createElement(AssetImage.Label, {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				imageKey = "ToggleFill",
				ImageColor3 = p.Theme.Success.Color,
				ImageTransparency = self.fillTransparency,
			}),
			Knob = Roact.createElement(AssetImage.Label, {
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 42, 0, 42),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = self.knobPosition,
				imageKey = "ToggleKnob",
				ImageTransparency = divideTransparency(0, if self.props.disabled then 4 else 1),
				ZIndex = 2,
			}),
		})
	end)
end

function ToggleSwitch:render()
	return fn(function(callback)
		return self:renderWithSelectionCursor(callback)
	end)
end

function ToggleSwitch:didUpdate()
	local v = if self.props.checked then 1 else 0
	self.motor:setGoal(Otter.spring(v, v2))
end

function ToggleSwitch:willUnmount()
	self.motor:destroy()
end

return ToggleSwitch