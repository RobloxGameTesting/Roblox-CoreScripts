local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact08
local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local ReachedThreshold = require(ViewRecycler.Core.ViewportBehavior.ReachedThreshold)
local Types = require(ViewRecycler.Core.Types)

local PaginationEdges = {}

local validate

if FFlagViewRecyclerReact084 then
	function validate(value)
		if value.startReachedThreshold ~= nil then
			ReachedThreshold.validate(value.startReachedThreshold, "Virtualizer: startReachedThreshold")
		end
	end
else
	validate = nil
	if FFlagViewRecyclerReact08 then
		function validate(value)
			if value.startReachedThreshold ~= nil then
				ReachedThreshold.validate(value.startReachedThreshold, "Virtualizer: startReachedThreshold")
			end
		end
	end
end

function PaginationEdges.hasStructuralChange(p): boolean
	for _, change in p.changes do
		if change.type ~= DataSourceChangeType.Update then
			return true
		end
	end
	return false
end

if FFlagViewRecyclerReact084 then
	function PaginationEdges.create(p)
		validate(p)
		local v = p
		local flag = true
		local flag2 = true

		return {
			configure = function(options)
				validate(options)
				v = options
			end,
			isEnabled = function()
				return v.startReachedEnabled or v.endReachedEnabled
			end,
			check = function(data, flag3)
				if flag3 then
					flag = true
					flag2 = true
				end

				local resolved = ReachedThreshold.resolve(v.startReachedThreshold, data.viewportLength, 0)
				local flag4 = resolved >= data.scrollOffset
				local atEnd = data.atEnd
				local startReachedEnabled = flag4 and flag and v.startReachedEnabled
				local endReachedEnabled = atEnd and flag2 and v.endReachedEnabled

				if startReachedEnabled then
					flag = false
				elseif not flag4 then
					flag = true
				end
				if endReachedEnabled then
					flag2 = false
				elseif not atEnd then
					flag2 = true
				end

				return startReachedEnabled, endReachedEnabled
			end,
		}
	end
elseif FFlagViewRecyclerReact08 then
	function PaginationEdges.create(p)
		validate(p)
		local v = p
		local flag = true
		local flag2 = true

		return {
			configure = function(options)
				validate(options)
				v = options
			end,
			isEnabled = function()
				return v.startReachedEnabled or v.endReachedEnabled
			end,
			check = function(data, flag3)
				if flag3 then
					flag = true
					flag2 = true
				end

				local resolved = ReachedThreshold.resolve(v.startReachedThreshold, data.viewportLength, 0)
				local flag4 = resolved >= data.scrollOffset
				local atEnd = data.atEnd
				local startReachedEnabled = flag4 and flag and v.startReachedEnabled
				local endReachedEnabled = atEnd and flag2 and v.endReachedEnabled

				if startReachedEnabled then
					flag = false
				elseif not flag4 then
					flag = true
				end
				if endReachedEnabled then
					flag2 = false
				elseif not atEnd then
					flag2 = true
				end

				return startReachedEnabled, endReachedEnabled
			end,
		}
	end
else
	function PaginationEdges.create(_)
		local flag = true
		local flag2 = true

		return {
			check = function(data)
				if data.rearmAfterStructureChange then
					flag = true
					flag2 = true
				end

				local flag3 = data.scrollOffset <= data.startThreshold
				local atEnd = data.atEnd
				local canReachStart = flag3 and flag and data.canReachStart
				local canReachEnd = atEnd and flag2 and data.canReachEnd

				if canReachStart then
					flag = false
				elseif not flag3 then
					flag = true
				end
				if canReachEnd then
					flag2 = false
				elseif not atEnd then
					flag2 = true
				end

				return {
					startReached = canReachStart,
					endReached = canReachEnd,
				}
			end,
		}
	end
end

return PaginationEdges