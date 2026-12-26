local instances = {}

local function register(key: string, p)
	instances[key] = p
end

local function resolve(key: string)
	return instances[key]
end

local function destroy(key: string)
	local instance = instances[key]
	if instance then
		instances[key] = nil
		instance:Destroy()
	end
end

local function clear()
	local previousInstances = instances
	instances = {}
	for _, previousInstance in previousInstances do
		previousInstance:Destroy()
	end
end

return {
	register = register,
	resolve = resolve,
	destroy = destroy,
	clear = clear,
}