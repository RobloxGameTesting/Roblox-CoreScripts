local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact08
local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)

local VisibleItemsPresentation = {}

function VisibleItemsPresentation.new(callback)
	local flag = true
	local flag2 = false
	local v
	local object = setmetatable({}, { __mode = "k" })

	local function check()
		local v2 = v
		if not flag or flag2 or v2 == nil then
			return
		end
		local visibleRange = v2.visibleRange
		if visibleRange.lastIndex < visibleRange.firstIndex then
			return
		end
		local count = 0
		for _, mountedView in v2.mountedViews do
			local index = mountedView.state.index
			if index ~= nil and index >= visibleRange.firstIndex and index <= visibleRange.lastIndex then
				if object[mountedView.itemView] ~= mountedView.state.assignment then
					return
				end
				count += 1
			end
		end
		if count <= visibleRange.lastIndex - visibleRange.firstIndex then
			return
		end
		flag = false
		local fn = callback()
		if fn ~= nil then
			fn(table.freeze({ visibleRange = visibleRange }))
		end
	end

	return {
		rearm = function()
			flag = true
		end,
		present = function(p, p2, callback)
			flag2 = true
			local success, result

			if FFlagViewRecyclerReact084 then
				success, result = pcall(callback)
			else
				success = nil
				result = nil
				if FFlagViewRecyclerReact08 then
					success, result = pcall(callback)
				else
					callback()
				end
			end
			flag2 = false
			v = p
			if if FFlagViewRecyclerReact084 then not success else FFlagViewRecyclerReact08 then
				if FFlagViewRecyclerReact084 or not success then
					error(result, 0)
				end
			end

			if p2 == 0 then
				flag = true
			else
				check()
			end
		end,
		presentationChanged = function(key, p)
			object[key] = p
			check()
		end,
	}
end

return VisibleItemsPresentation