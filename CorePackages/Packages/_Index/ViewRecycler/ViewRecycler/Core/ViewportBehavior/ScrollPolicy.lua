local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local AutoScroll = require(script.Parent.AutoScroll)
local AutoScrollTarget = require(ViewRecycler.Core.Enums.AutoScrollTarget)
local PaginationEdges = require(script.Parent.PaginationEdges)
local ReachedThreshold = require(script.Parent.ReachedThreshold)
local ScrollAlignment = require(ViewRecycler.Core.Enums.ScrollAlignment)
local Types = require(ViewRecycler.Core.Types)
local InitialScrollPosition = require(script.Parent.InitialScrollPosition)

local function validate(data) -- 2 equivalent calls inferred from this helper
	AutoScroll.validate(data.autoScrollOnChange)
	if data.autoScrollThreshold ~= nil then
		ReachedThreshold.validate(data.autoScrollThreshold, "Virtualizer: autoScrollThreshold")
	end
	if data.startReachedThreshold ~= nil then
		ReachedThreshold.validate(data.startReachedThreshold, "Virtualizer: startReachedThreshold")
	end
end

local function createScrollPolicy(data)
	validate(data) -- inferred equivalent call
	local v = data
	local initialScrollPosition = InitialScrollPosition()
	local autoScroll = AutoScroll.create()
	local paginationEdges = PaginationEdges.create()

	local function settleInitialEnd(p: number?, itemCount: number): number? -- 3 equivalent calls inferred from this helper
		if p ~= nil and itemCount > 0 and v.initialScrollAlignment == ScrollAlignment.End then
			autoScroll.settleAt(AutoScrollTarget.End)
		end
		return p
	end

	local function followThreshold(viewportLength: number) -- 1 equivalent call inferred from this helper
		return ReachedThreshold.resolve(v.autoScrollThreshold, viewportLength, 1)
	end

	return {
		configure = function(data)
			validate(data) -- inferred equivalent call
			v = data
		end,
		contentLengthChanged = function(p)
			return autoScroll.getSettleOffset(p.contentLength, p.viewportLength)
		end,
		dataChanged = function(data, p)
			local result = initialScrollPosition.onDataSourceChange(
				data.itemCount,
				v.initialScrollAlignment,
				data.getScrollOffsetForItem
			)
			local result2 = autoScroll.onDataSourceChanged(
				AutoScroll.resolveTarget(v.autoScrollOnChange, p, followThreshold(p.viewportLength))
			)
			if result2 ~= false then
				return AutoScroll.getTargetOffset(
					result2,
					data.scrollState.contentLength,
					data.scrollState.viewportLength
				)
			end
			return settleInitialEnd(result, data.itemCount) -- inferred equivalent call
		end,
		dataReplaced = function(p)
			local result = initialScrollPosition.onDataSourceReplaced(
				p.itemCount,
				v.initialScrollAlignment,
				p.getScrollOffsetForItem
			)
			settleInitialEnd(result, p.itemCount) -- inferred equivalent call
			return result
		end,

		viewportChanged = function(data)
			local scrollState = data.scrollState
			if data.itemCount == 0 or scrollState.contentLength > 0 then
				local result = initialScrollPosition.onViewportChanged(
					data.itemCount,
					v.initialScrollAlignment,
					data.getScrollOffsetForItem
				)
				settleInitialEnd(result, data.itemCount) -- inferred equivalent call

				if result ~= nil then
					return result
				end

				return autoScroll.getSettleOffset(scrollState.contentLength, scrollState.viewportLength)
			end
			return nil
		end,
		observe = function(p)
			autoScroll.onScrollOffsetChanged(
				p,
				followThreshold(p.viewportLength), -- inferred equivalent call
				AutoScroll.followedEdge(v.autoScrollOnChange)
			)
		end,
		pin = autoScroll.pin,
		checkEdges = function(data, p: number, rearmAfterStructureChange)
			if not v.startReachedEnabled and not v.endReachedEnabled then
				return false, false
			end
			local viewportLength = data.viewportLength
			if viewportLength <= 0 or p > 0 and data.contentLength == 0 then
				return false, false
			end
			local result = paginationEdges.check({
				scrollOffset = data.scrollOffset,
				viewportLength = viewportLength,
				contentLength = data.contentLength,
				startThreshold = ReachedThreshold.resolve(v.startReachedThreshold, viewportLength, 0),
				atEnd = data.atEnd,
				canReachStart = v.startReachedEnabled,
				canReachEnd = v.endReachedEnabled,
				rearmAfterStructureChange = rearmAfterStructureChange,
			})
			return result.startReached, result.endReached
		end,
		reachesEdges = function()
			return v.startReachedEnabled or v.endReachedEnabled
		end,
	}
end

return createScrollPolicy