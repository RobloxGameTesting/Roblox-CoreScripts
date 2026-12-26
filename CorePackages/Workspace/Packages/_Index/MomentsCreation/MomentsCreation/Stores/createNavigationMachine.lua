local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Signals = require(parent.Signals)

local CreationFlowState = require(MomentsCreation.Enums.CreationFlowState)
local FFlagMomentsReframeTool = require(MomentsCreation.Flags.FFlagMomentsReframeTool)

local createSignal = Signals.createSignal

local Gallery = CreationFlowState.Gallery
local Preview = CreationFlowState.Preview
local Music = CreationFlowState.Music
local TextOverlay = CreationFlowState.TextOverlay
local Trimming = CreationFlowState.Trimming
local Description = CreationFlowState.Description
local StickerOverlay = CreationFlowState.StickerOverlay
local Voice = CreationFlowState.Voice
local Reframe = CreationFlowState.Reframe

local dict = {
	[Gallery] = { [Preview] = true },
	[Preview] = {
		[Gallery] = true,
		[Trimming] = true,
		[Music] = true,
		[TextOverlay] = true,
		[Voice] = true,
		[Description] = true,
		[StickerOverlay] = true,
	},
	[Trimming] = { [Preview] = true },
	[Music] = { [Preview] = true },
	[TextOverlay] = { [Preview] = true },
	[Voice] = { [Preview] = true },
	[Description] = { [Preview] = true },
	[StickerOverlay] = { [Preview] = true },
}

if FFlagMomentsReframeTool then
	dict[Preview][Reframe] = true
	dict[Reframe] = { [Preview] = true }
end

local function createNavigationMachine(p)
	local signal, fn = createSignal(p or Gallery)

	local function canNavigate(key): boolean -- 1 equivalent call inferred from this helper
		local result = signal(false)
		if result == key then
			return true
		end
		local entry = dict[result]
		return entry ~= nil and entry[key] == true
	end

	local function navigate(p): boolean
		if not canNavigate(p) then -- inferred equivalent call
			return false
		end
		fn(p)
		return true
	end

	local function reset(p)
		fn(p)
	end

	return {
		getStep = signal,
		canNavigate = canNavigate,
		navigate = navigate,
		reset = reset,
	}
end

return createNavigationMachine