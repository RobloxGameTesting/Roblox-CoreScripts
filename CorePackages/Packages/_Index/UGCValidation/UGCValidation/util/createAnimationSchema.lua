local parent = script.Parent.Parent
local Constants = require(parent.Constants)

local function createAnimationEntry(a: boolean?, b: boolean?)
	local animation = { ClassName = "Animation" }
	if a then
		animation._optional = true
	end
	if b then
		animation._children = {
			{
				Name = "Weight",
				ClassName = "NumberValue",
				_optional = true,
			},
		}
	end
	return animation
end

local function createStringValueWithAnimations(name: string, p: number, flag: boolean?) -- 1 equivalent call inferred from this helper
	local children = {}
	table.insert(children, createAnimationEntry(false, flag))

	if p > 1 then
		table.insert(children, createAnimationEntry(true, flag))
	end

	return {
		Name = name,
		ClassName = "StringValue",
		_children = children,
	}
end

local function createAnimationSchema(assetType)
	local entry = Constants.ANIMATION_ASSET_INFO[assetType]
	assert(entry, `No ANIMATION_ASSET_INFO for {assetType}`)

	local children = {}

	if assetType == Enum.AssetType.IdleAnimation then
		table.insert(children, createStringValueWithAnimations("idle", 2, true))
	else
		for _, stringValueName in entry.stringValueNames do
			table.insert(children, createStringValueWithAnimations(stringValueName, 1)) -- inferred equivalent call
		end
	end

	return {
		Name = "R15Anim",
		ClassName = "Folder",
		_children = children,
	}
end

return createAnimationSchema