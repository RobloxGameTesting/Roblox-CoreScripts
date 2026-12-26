local dict = table.freeze({
	wave = table.freeze({ r6 = 128777973, r15 = 507770239 }),
	point = table.freeze({ r6 = 128853357, r15 = 507770453 }),
	dance = table.freeze({ r6 = 182435998, r15 = 507771019 }),
	dance2 = table.freeze({ r6 = 182436842, r15 = 507776043 }),
	dance3 = table.freeze({ r6 = 182436935, r15 = 507777268 }),
	laugh = table.freeze({ r6 = 129423131, r15 = 507770818 }),
	cheer = table.freeze({
		r6 = 129423030,
		r15 = 507770677,
	}),
})
local set = {}
for k in dict do
	set[k] = true
end
table.freeze(set)

local function resolve(key: string, humanoidRigType)
	local entry = dict[key]
	if humanoidRigType == Enum.HumanoidRigType.R6 then
		return entry.r6
	end
	return entry.r15
end

local function isName(value): boolean
	return typeof(value) == "string" and set[value] == true
end

return {
	resolve = resolve,
	isName = isName,
}