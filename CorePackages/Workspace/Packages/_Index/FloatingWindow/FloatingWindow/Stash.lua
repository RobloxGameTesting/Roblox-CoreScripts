local Corner = require(script.Parent.Corner)
local Edge = require(script.Parent.Edge)
local Geometry = require(script.Parent.Geometry)
local Types = require(script.Parent.Types)

local Stash = {}

local function hiddenFractionPastEdge(center: Vector2, boundsSize: Vector2, windowSize: Vector2, edge): number -- 1 equivalent call inferred from this helper
	local halfWindowSize = windowSize / 2
	if edge == Edge.Left then
		local dx = halfWindowSize.X - center.X
		return dx / windowSize.X
	end
	local x = center.X + halfWindowSize.X - boundsSize.X
	return x / windowSize.X
end

function Stash.resolveEdge(center: Vector2, boundsSize: Vector2, windowSize: Vector2, p)
	local edge
	local minimumHiddenFraction = p.minimumHiddenFraction
	for _, edge2 in p.edges do
		local hiddenFractionPastEdge2 = hiddenFractionPastEdge(center, boundsSize, windowSize, edge2) -- inferred equivalent call
		if hiddenFractionPastEdge2 > minimumHiddenFraction then
			edge = edge2
			minimumHiddenFraction = hiddenFractionPastEdge2
		end
	end
	return edge
end

function Stash.target(center: Vector2, boundsSize: Vector2, windowSize: Vector2, p, p2, screenInset: number): Vector2
	local clampedCenter = Geometry.clampCenter(center, boundsSize, windowSize)
	local halfWindowSize = windowSize / 2
	if p2 == Edge.Left then
		return Vector2.new(p.visiblePixels - halfWindowSize.X - screenInset, clampedCenter.Y)
	end
	return Vector2.new(boundsSize.X + halfWindowSize.X - p.visiblePixels + screenInset, clampedCenter.Y)
end

function Stash.clampCenter(center: Vector2, boundsSize: Vector2, windowSize: Vector2, p)
	local centerLimits = Geometry.centerLimits(boundsSize, windowSize)
	if table.find(p.edges, Edge.Left) ~= nil then
		centerLimits.left = -math.huge
	end
	if table.find(p.edges, Edge.Right) ~= nil then
		centerLimits.right = math.huge
	end
	return Geometry.clampToLimits(center, centerLimits)
end

local function stashedSpot(p, data, p2, edge)
	local center = Stash.target(data.center, data.boundsSize, data.windowSize, p2, edge, data.screenInset(edge))
	local normalizedCenter = Geometry.normalizedCenter(center, data.boundsSize)
	return {
		center = center,
		corner = p.corner,
		edge = edge,
		normalizedPosition = Vector2.new(if edge == Edge.Left then 0 else 1, normalizedCenter.Y),
	}
end

local function allowedEdge(edge, p) -- 2 equivalent calls inferred from this helper
	if edge == nil or table.find(p.edges, edge) == nil then
		return nil
	end
	return edge
end

function Stash.follow(data, p)
	local allowedEdge2 = allowedEdge(data.dock.edge, p) -- inferred equivalent call
	if allowedEdge2 ~= nil then
		return Stash.target(
			data.center, data.boundsSize, data.windowSize, p, allowedEdge2, data.screenInset(allowedEdge2)
		)
	end
	return Stash.clampCenter(data.center, data.boundsSize, data.windowSize, p)
end

function Stash.release(p, data, p2)
	local edge = Stash.resolveEdge(data.center, data.boundsSize, data.windowSize, p2)
	if edge == nil then
		return p
	end
	return stashedSpot(p, data, p2, edge)
end

function Stash.rest(p, data, p2)
	local edge = allowedEdge(data.dock.edge, p2) -- inferred equivalent call
	if edge == nil then
		return p
	end
	return stashedSpot(p, data, p2, edge)
end

return Stash