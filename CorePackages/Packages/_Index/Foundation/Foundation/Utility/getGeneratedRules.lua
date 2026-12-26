local Foundation = script:FindFirstAncestor("Foundation")

local ColorMode = require(Foundation.Enums.ColorMode)
local Device = require(Foundation.Enums.Device)
local Flags = require(Foundation.Utility.Flags)
local FontName = require(Foundation.Enums.FontName)
local ThemeName = require(Foundation.Enums.ThemeName)

local TypographyVariants = require(Foundation.Generated.StyleRules.TypographyVariants)

local functions = {
	Common = function()
		return require(Foundation.Generated.StyleRules.CommonAttribute)
	end,
	Console = function()
		return require(Foundation.Generated.StyleRules.ConsoleAttribute)
	end,
	Desktop = function()
		return require(Foundation.Generated.StyleRules.DesktopAttribute)
	end,
}

local dict = {
	[ThemeName.Christmas2026] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.Christmas2026.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.Christmas2026.LightAttribute)
		end,
	},
	[ThemeName.CircuitRush] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.CircuitRush.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.CircuitRush.LightAttribute)
		end,
	},
	[ThemeName.Classic] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.Classic.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.Classic.LightAttribute)
		end,
	},
	[ThemeName.CosmicDust] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.CosmicDust.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.CosmicDust.LightAttribute)
		end,
	},
	[ThemeName.Default] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.Default.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.Default.LightAttribute)
		end,
	},
	[ThemeName.ElectricLime] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.ElectricLime.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.ElectricLime.LightAttribute)
		end,
	},
	[ThemeName.Halloween2026] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.Halloween2026.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.Halloween2026.LightAttribute)
		end,
	},
	[ThemeName.HyperPlum] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.HyperPlum.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.HyperPlum.LightAttribute)
		end,
	},
	[ThemeName.InfernoBlast] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.InfernoBlast.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.InfernoBlast.LightAttribute)
		end,
	},
	[ThemeName.Kids] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.Kids.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.Kids.LightAttribute)
		end,
	},
	[ThemeName.KineticEnergy] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.KineticEnergy.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.KineticEnergy.LightAttribute)
		end,
	},
	[ThemeName.LavaGlow] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.LavaGlow.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.LavaGlow.LightAttribute)
		end,
	},
	[ThemeName.NebulaDrift] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.NebulaDrift.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.NebulaDrift.LightAttribute)
		end,
	},
	[ThemeName.NitroFrost] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.NitroFrost.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.NitroFrost.LightAttribute)
		end,
	},
	[ThemeName.PixelPop] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.PixelPop.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.PixelPop.LightAttribute)
		end,
	},
	[ThemeName.PolarFreeze] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.PolarFreeze.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.PolarFreeze.LightAttribute)
		end,
	},
	[ThemeName.QuantumPulse] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.QuantumPulse.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.QuantumPulse.LightAttribute)
		end,
	},
	[ThemeName.StarBurst] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.StarBurst.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.StarBurst.LightAttribute)
		end,
	},
	[ThemeName.SuperCharge] = {
		Dark = function()
			return require(Foundation.Generated.StyleRules.SuperCharge.DarkAttribute)
		end,
		Light = function()
			return require(Foundation.Generated.StyleRules.SuperCharge.LightAttribute)
		end,
	},
}

local BuilderSans = FontName.BuilderSans

local builderSans = {
	[FontName.BuilderSans] = {
		Desktop = function()
			return require(Foundation.Generated.StyleRules.Typography.BuilderSans.DesktopAttribute)
		end,
		Console = function()
			return require(Foundation.Generated.StyleRules.Typography.BuilderSans.ConsoleAttribute)
		end,
	},
	[FontName.Cartoon] = {
		Desktop = function()
			return require(Foundation.Generated.StyleRules.Typography.Cartoon.DesktopAttribute)
		end,
		Console = function()
			return require(Foundation.Generated.StyleRules.Typography.Cartoon.ConsoleAttribute)
		end,
	},
}

local function getGeneratedRules(p, key, p2)
	local key2 = p or ThemeName.Default

	local common = functions.Common()
	local v = dict[key2] or dict[ThemeName.Default]
	local result = v[key]()

	local v2
	if p2 == Device.Console and not Flags.FoundationDisableTokenScaling then
		v2 = functions[Device.Console]()
	else
		v2 = functions[Device.Desktop]()
	end

	if not result or not v2 or not common then
		return {}
	end

	local clone = table.clone(v2)

	for k, v3 in common do
		clone[k] = v3
	end

	for k, v3 in result do
		clone[k] = v3
	end
	local builderSans2 = builderSans[TypographyVariants[key2] or BuilderSans] or builderSans[BuilderSans]
	local key3
	if p2 == Device.Console and not Flags.FoundationDisableTokenScaling then
		key3 = Device.Console
	else
		key3 = Device.Desktop
	end
	local builderSan = builderSans2[key3]

	if builderSan then
		local result2 = builderSan()
		if result2 then
			for k, v3 in result2 do
				clone[k] = v3
			end
		end
	end

	return clone
end

return getGeneratedRules