local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")
local parent = RecycledInlineLayout.Parent

local CollectionService = game:GetService("CollectionService")

local React = require(parent.React)

local function useTestId(id, items, count)
	React.useLayoutEffect(function()
		local v = if count ~= nil
			then React.joinBindings({ id = id, count = count })
			else id:map(function(id: string?)
				return { id = id }
			end)
		local valuesByKey = {}
		local function apply(value)
			for i, item in items do
				local current = item.current
				local id = if value.count == nil or i <= value.count then value.id else nil
				if current ~= nil and valuesByKey[current] ~= id then
					if valuesByKey[current] ~= nil then
						CollectionService:RemoveTag(current, "data-testid=" .. valuesByKey[current])
					end
					valuesByKey[current] = id
					if id ~= nil then
						CollectionService:AddTag(current, "data-testid=" .. id)
					end
				end
			end
		end
		apply(v:getValue())
		local fn = React.__subscribeToBinding(v, apply)
		return function()
			fn()
			for instance, value in valuesByKey do
				CollectionService:RemoveTag(instance, "data-testid=" .. value)
			end
		end
	end)
end

return useTestId