-- 2 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Array = LuauPolyfill.Array

local GraphQLError = require(parent.error.GraphQLError).GraphQLError

local NoFragmentCyclesRule = {}

function NoFragmentCyclesRule.NoFragmentCyclesRule(context)
	local visitedFrags = {}

	local spreadPath = {}

	local spreadPathIndexByName = {}

	local function detectCycleRecursive(fragment)
		if visitedFrags[fragment.name.value] then
			return
		end

		local fragmentName = fragment.name.value
		visitedFrags[fragmentName] = true

		local spreadNodes = context:getFragmentSpreads(fragment.selectionSet)

		if #spreadNodes == 0 then
			return
		end

		spreadPathIndexByName[fragmentName] = #spreadPath

		for _, spreadNode in ipairs(spreadNodes) do
			local spreadName = spreadNode.name.value
			local cycleIndex = spreadPathIndexByName[spreadName]

			table.insert(spreadPath, spreadNode)

			if cycleIndex == nil then
				local spreadFragment = context:getFragment(spreadName)
				if spreadFragment then
					detectCycleRecursive(spreadFragment)
				end
			else
				local cyclePath = Array.slice(spreadPath, cycleIndex + 1)
				local viaPath = table.concat(
					Array.map(Array.slice(cyclePath, 1, #cyclePath), function(p)
						return '"' .. p.name.value .. '"'
					end),
					", "
				)

				context:reportError(
					GraphQLError.new(
						('Cannot spread fragment "%s" within itself'):format(spreadName)
							.. (viaPath ~= "" and (" via %s."):format(viaPath) or "."),
						cyclePath
					)
				)
			end
			table.remove(spreadPath)
		end

		spreadPathIndexByName[fragmentName] = nil
	end

	return {
		OperationDefinition = function(): boolean
			return false
		end,
		FragmentDefinition = function(_, fragment): boolean
			detectCycleRecursive(fragment)
			return false
		end,
	}
end

return NoFragmentCyclesRule