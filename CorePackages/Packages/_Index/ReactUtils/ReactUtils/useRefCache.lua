local ReactUtils = script:FindFirstAncestor("ReactUtils")
local parent = ReactUtils.Parent
local React = require(parent.React)

local function useRefCache()
	local ref = React.useRef(nil)

	if ref.current == nil then
		local current = {}

		setmetatable(current, {
			__index = function(self, key)
				local ref = React.createRef()
				current[key] = ref
				return ref
			end,
			__tostring = function(self)
				local v = "{"

				for k, item in pairs(self) do
					v = ("%s\n\t%s -> %s"):format(v, tostring(k), tostring(item))
				end

				return v .. "\n}"
			end,
		})

		ref.current = current
	end

	return ref.current
end

return useRefCache