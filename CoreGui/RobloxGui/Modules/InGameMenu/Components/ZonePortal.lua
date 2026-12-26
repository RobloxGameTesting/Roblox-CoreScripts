local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t

local UIBlox = InGameMenuDependencies.UIBlox
local Foundation = require(CorePackages.Packages.Foundation)
local FFlagCoreUiMigrateUIBloxToFoundation = require(CorePackages.Workspace.Packages.SharedFlags).FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind

local Package = script.Parent.Parent
local Constants = require(Package.Resources.Constants)
local Direction = require(Package.Enums.Direction)
local SetCurrentZone = require(Package.Actions.SetCurrentZone)

local PortalSize = Constants.Zone.PortalSize

local byDirection = {
	[Direction.Up] = {
		size = UDim2.new(1, 0, 0, PortalSize),
		position = UDim2.new(0, 0, 0, 0),
	},
	[Direction.Down] = {
		size = UDim2.new(1, 0, 0, PortalSize),
		position = UDim2.new(0, 0, 1, -PortalSize),
	},
	[Direction.Left] = {
		size = UDim2.new(0, PortalSize, 1, 0),
		position = UDim2.new(0, 0, 0, 0),
	},
	[Direction.Right] = {
		size = UDim2.new(0, PortalSize, 1, 0),
		position = UDim2.new(1, -PortalSize, 0, 0),
	},
}

local ZonePortal = Roact.PureComponent:extend("ZonePortal")

ZonePortal.validateProps = t.strictInterface({
	targetZone = t.number,
	direction = Direction.isEnumValue,

	setCurrentZone = t.optional(t.callback),
})

function ZonePortal.render(p)
	local direction = p.props.direction
	local entry = byDirection[direction]

	return fn(function(callback)
		return Roact.createElement("Frame", {
			Size = entry.size,
			Position = entry.position,
			BackgroundTransparency = 1,
			Selectable = true,
			ZIndex = 2147483647,
			SelectionImageObject = callback(v.Invisible),
			[Roact.Event.SelectionGained] = function()
				p.props.setCurrentZone(p.props.targetZone)
			end,
		})
	end)
end

ZonePortal = RoactRodux.UNSTABLE_connect2(nil, function(callback)
	return {
		setCurrentZone = function(currentZone)
			return callback(SetCurrentZone(currentZone))
		end,
	}
end)(ZonePortal)

return ZonePortal