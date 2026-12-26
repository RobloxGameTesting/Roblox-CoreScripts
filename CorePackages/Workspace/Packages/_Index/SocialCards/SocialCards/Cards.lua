local parent = script.Parent
local parent2 = parent.Parent

local Cryo = require(parent2.Cryo)
local Foundation = require(parent2.Foundation)
local React = require(parent2.React)

local altTextCard = require(parent.Components).AltTextCard.AltTextCard
local cardComponent = require(parent.utils).CardsHelper.CardComponent
local CardsType = require(parent.CardsType)

local useTokens = Foundation.Hooks.useTokens

local v = {
	anchorPoint = Vector2.new(0, 0),
	layoutOrder = 1,
	position = UDim2.fromScale(0, 0),
}

local function renderCard(card, conversationId: string?, otherParticipantIds, analyticsInfo, tokens)
	local v = {}

	for _, component in ipairs(card.components) do
		if cardComponent[component.type] then
			local joined = Cryo.Dictionary.join(component.data, {
				conversationId = conversationId,
				otherParticipantIds = otherParticipantIds,
			})
			if analyticsInfo then
				joined = Cryo.Dictionary.join(joined, analyticsInfo)
			end

			table.insert(v, React.createElement(cardComponent[component.type], joined))
		else
			v = { React.createElement(altTextCard, { altText = card.alt_text }) }
			break
		end
	end
	return React.createElement(Foundation.View, {
		AutomaticSize = Enum.AutomaticSize.XY,
		backgroundStyle = tokens.Color.Shift.Shift_200,
		cornerRadius = UDim.new(0, tokens.Radius.Large),
	}, v)
end

local function Cards(p)
	local union = Cryo.Dictionary.union(v, p)
	local tokens = useTokens()

	local cards = {}

	for _, card in pairs(union.cards) do
		table.insert(
			cards,
			renderCard(card, union.conversationId, union.otherParticipantIds, union.analyticsInfo, tokens)
		)
	end

	return React.createElement(Foundation.View, {
		AutomaticSize = Enum.AutomaticSize.XY,
		AnchorPoint = union.anchorPoint,
		Position = union.position,
		LayoutOrder = union.layoutOrder,
	}, cards)
end

return Cards