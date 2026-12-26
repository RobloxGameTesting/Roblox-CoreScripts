local ChangeHistoryService = game:GetService("ChangeHistoryService")

local ReactUtils = script:FindFirstAncestor("ReactUtils")

local parent = ReactUtils.Parent
local React = require(parent.React)

local LUAU_ANALYZE_ERROR = require(ReactUtils.LUAU_ANALYZE_ERROR)

local function useHistory(p, callback, p2)
	local ref = React.useRef(p)
	local ref2 = React.useRef({})
	local ref3 = React.useRef({})

	React.useEffect(function()
		local onUndoConnection = ChangeHistoryService.OnUndo:Connect(function(key)
			local current = ref2.current
			local refCurrent = ref3.current

			assert(current ~= nil, LUAU_ANALYZE_ERROR)
			assert(refCurrent ~= nil, LUAU_ANALYZE_ERROR)

			if not current[key] or #current[key] == 0 then
				return
			end

			if not refCurrent[key] then
				refCurrent[key] = {}
			end

			local index = #current[key]
			local current2 = current[key][index]

			table.insert(refCurrent[key], ref.current)
			table.remove(current[key], index)

			ref.current = current2
			callback(current2)

			ref2.current = current
			ref3.current = refCurrent
		end)

		local onRedoConnection = ChangeHistoryService.OnRedo:Connect(function(key)
			local current = ref2.current
			local refCurrent = ref3.current

			assert(current ~= nil, LUAU_ANALYZE_ERROR)
			assert(refCurrent ~= nil, LUAU_ANALYZE_ERROR)

			if not refCurrent[key] or #refCurrent[key] == 0 then
				return
			end

			local index = #refCurrent[key]
			local current2 = refCurrent[key][index]

			table.insert(current[key], ref.current)
			table.remove(refCurrent[key], index)

			assert(current2 ~= nil, LUAU_ANALYZE_ERROR)

			ref.current = current2
			callback(current2)

			ref2.current = current
			ref3.current = refCurrent
		end)

		return function()
			onUndoConnection:Disconnect()
			onRedoConnection:Disconnect()
		end
	end, p2)

	React.useEffect(function()
		ref2.current = {}
		ref3.current = {}
	end, p2)

	local callback2 = React.useCallback(function(waypoint: string, current)
		local refCurrent = ref2.current

		assert(refCurrent ~= nil, LUAU_ANALYZE_ERROR)

		if not refCurrent[waypoint] then
			refCurrent[waypoint] = {}
		end

		ref3.current = {}

		ChangeHistoryService:SetWaypoint(waypoint)

		if typeof(ref.current) == "table" then
			table.insert(refCurrent[waypoint], table.clone(ref.current))
		else
			table.insert(refCurrent[waypoint], ref.current)
		end

		ref.current = current
		ref2.current = refCurrent
	end, p2)

	return callback2
end

return useHistory