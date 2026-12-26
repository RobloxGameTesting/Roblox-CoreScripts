local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local AutoScrollPolicy = require(ViewRecycler.Core.Enums.AutoScrollPolicy)
local AutoScrollTarget = require(ViewRecycler.Core.Enums.AutoScrollTarget)
local Types = require(ViewRecycler.Core.Types)

local AutoScroll = {}

function AutoScroll.followedEdge(p)
	if p == AutoScrollPolicy.WhenAtStart then
		return AutoScrollTarget.Start
	elseif p == AutoScrollPolicy.WhenAtEnd then
		return AutoScrollTarget.End
	end
	return nil
end

function AutoScroll.distanceFromEdge(p, p2)
	return if p == AutoScrollTarget.Start then p2.scrollOffset else p2.distanceFromEnd
end

function AutoScroll.validate(value)
	assert(
		value == nil or AutoScroll.followedEdge(value) ~= nil,
		"Virtualizer: autoScrollOnChange must be AutoScrollPolicy.WhenAtStart or AutoScrollPolicy.WhenAtEnd"
	)
end

function AutoScroll.resolveTarget(p, p2, p3: number)
	local followedEdge = AutoScroll.followedEdge(p)
	if followedEdge ~= nil and AutoScroll.distanceFromEdge(followedEdge, p2) <= p3 then
		return followedEdge
	end
	return false
end

function AutoScroll.getTargetOffset(p, p2: number, p3: number): number
	return if p == AutoScrollTarget.Start then 0 else math.max(0, p2 - p3)
end

function AutoScroll.create()
	local v
	local v2 = false

	local function settle(p) -- 4 equivalent calls inferred from this helper
		v2 = v2 and p == v
		v = p
	end

	return {
		onDataSourceChanged = function(p)
			if p == false then
				if v2 then
					return v
				end
				settle(nil) -- inferred equivalent call
				return false
			end
			settle(p) -- inferred equivalent call
			return p
		end,

		settleAt = settle,
		pin = function(p)
			v = p
			v2 = true
		end,

		getSettleOffset = function(a, b)
			local v3 = v
			if v3 == nil then
				return nil
			end
			return AutoScroll.getTargetOffset(v3, a, b)
		end,

		onScrollOffsetChanged = function(p, p2, p3)
			local v3 = v
			if v3 ~= nil and AutoScroll.distanceFromEdge(v3, p) <= p2 then
				return
			end
			if p3 ~= nil and AutoScroll.distanceFromEdge(p3, p) <= p2 then
				settle(p3) -- inferred equivalent call
			else
				settle(nil) -- inferred equivalent call
			end
		end,
	}
end

return AutoScroll