local dependencies = require(script.Parent.Parent.Parent.dependencies)
local Roact = dependencies.Roact

local mockProviders = require(script.Parent.mockProviders)

return function(p, instance)
	if instance == nil then
		instance = Instance.new("Frame")
	end
	local result = mockProviders(p)

	local tree = Roact.mount(result, instance)
	return instance, function()
		Roact.unmount(tree)
		instance:Destroy()
	end
end