local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local createAXShoppingCartStore = require(AvatarExperienceCatalog.Stores.createAXShoppingCartStore)
local useTimedOptionsFtux = require(AvatarExperienceCatalog.Hooks.useTimedOptionsFtux)

local FFlagAXMISWithBlackbird = SharedFlags.FFlagAXMISWithBlackbird
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXDurables2Option = AvatarExperienceFlags.FFlagAXDurables2Option
local duration = game:DefineFastInt("2OptionOfferPillTooltipTimeout", 5)

local function useCheckoutRowItemCardViewModel(p)
	local selectedTimedOptionPrice, setSelectedTimedOptionPrice = React.useState(function()
		if p.timedOptions then
			for _, timedOption in p.timedOptions do
				if timedOption.selected then
					return timedOption.price
				end
			end
		end
		return nil
	end)

	React.useEffect(
		function()
			if p.selectedTimedOptionIndexInReducer ~= nil then
				local timedOption = p.timedOptions and p.timedOptions[p.selectedTimedOptionIndexInReducer]
				if timedOption then
					setSelectedTimedOptionPrice(timedOption.price)
				end
			elseif FFlagAXMISWithBlackbird and p.timedOptions then
				for _, timedOption in p.timedOptions do
					if timedOption.selected then
						setSelectedTimedOptionPrice(timedOption.price)
						return
					end
				end
			end
		end,
		{ p.selectedTimedOptionIndexInReducer, if FFlagAXMISWithBlackbird then p.timedOptions else nil }
	)

	local state
	if FFlagAXDurables2Option then
		local setState
		local timedOptionsFtux = useTimedOptionsFtux()

		state, setState = React.useState(timedOptionsFtux.shouldShow2OptionOfferPillTooltip())

		React.useEffect(function()
			local thread = if state
				then task.delay(duration, function()
					setState(false)
					timedOptionsFtux.hide2OptionOfferPillTooltip()
				end)
				else nil

			return function()
				if thread then
					task.cancel(thread)
				end
			end
		end, { state, setState, timedOptionsFtux })
	end

	return {
		selectedTimedOptionPrice = selectedTimedOptionPrice,
		setSelectedTimedOptionPrice = setSelectedTimedOptionPrice,
		showOfferPillTooltip = if FFlagAXDurables2Option then state else nil,
	}
end

return useCheckoutRowItemCardViewModel