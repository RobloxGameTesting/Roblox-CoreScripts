local parent = script.Parent.Parent
local Types = require(parent.util.Types)

local function destroyHelper(items)
	for _, item in items do
		for _, v in item do
			if v.created and v.instance then
				v.instance:Destroy()
			end
		end
	end
end

return function(items, items2)
	destroyHelper(items)
	destroyHelper(items2)
end