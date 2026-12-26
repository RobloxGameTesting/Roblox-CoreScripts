local HttpService = game:GetService("HttpService")
local dependencies = require(script.Parent.Parent.Parent.dependencies)
local Roact = dependencies.Roact

local mockProviders = require(script.Parent.mockProviders)

return function(p, options)
	options = options or {}
	local instance = options.parent

	if instance == nil then
		instance = Instance.new("Frame")
		instance.Name = HttpService:GenerateGUID(false)
	end

	local result = mockProviders(p, options)
	local tree = Roact.mount(result, instance)
	return instance, function()
		Roact.unmount(tree)
		instance:Destroy()
	end
end