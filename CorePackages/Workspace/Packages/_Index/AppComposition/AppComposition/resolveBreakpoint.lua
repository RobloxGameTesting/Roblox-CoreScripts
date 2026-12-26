local parent = script:FindFirstAncestor("AppComposition").Parent
local Foundation = require(parent.Foundation)
local Breakpoint = Foundation.Enums.Breakpoint

local dict = {
	[Breakpoint.XSmall] = 360,
	[Breakpoint.Small] = 600,
	[Breakpoint.Medium] = 1140,
	[Breakpoint.Large] = 1520,
	[Breakpoint.XLarge] = 1920,
	[Breakpoint.XXLarge] = math.huge,
}

local list = {
	Breakpoint.XSmall,
	Breakpoint.Small,
	Breakpoint.Medium,
	Breakpoint.Large,
	Breakpoint.XLarge,
	Breakpoint.XXLarge,
}

local function resolveBreakpoint(x: number)
	for _, item in list do
		if x <= (dict[item] or 0) then
			return item
		end
	end
	return Breakpoint.XXLarge
end

return resolveBreakpoint