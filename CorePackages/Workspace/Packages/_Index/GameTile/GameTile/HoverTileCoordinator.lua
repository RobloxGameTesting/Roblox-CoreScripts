local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent
local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal

local HoverTileCoordinator = {}
HoverTileCoordinator.__index = HoverTileCoordinator

function HoverTileCoordinator.new()
	local self = {
		changed = Signal.new(),
		hoveredKey = nil,
		waitingForHover = nil,
	}
	setmetatable(self, HoverTileCoordinator)
	return self
end

function HoverTileCoordinator:requestHover(p: string)
	if self.hoveredKey == p then
		return
	end

	if self.waitingForHover == p then
		return
	end

	if self.hoveredKey == nil or self.waitingForHover ~= nil then
		self.hoveredKey = p
		self.waitingForHover = nil
		self.changed:fire(self.hoveredKey)
	else
		self.waitingForHover = p
	end
end

function HoverTileCoordinator:cancelHover(p: string)
	if self.hoveredKey == p then
		if self.waitingForHover ~= nil then
			self.hoveredKey = self.waitingForHover
			self.waitingForHover = nil
		else
			self.hoveredKey = nil
		end
		self.changed:fire(self.hoveredKey)
	elseif self.waitingForHover == p then
		self.waitingForHover = nil
	end
end

function HoverTileCoordinator:reset()
	local hoveredKey = self.hoveredKey
	self.waitingForHover = nil
	self.hoveredKey = nil
	if hoveredKey ~= nil then
		self.changed:fire(self.hoveredKey)
	end
end

HoverTileCoordinator.default = HoverTileCoordinator.new()

return HoverTileCoordinator