local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local DefaultSquadContract = require(script.Parent.DefaultSquadContract)
local SquadContractType = require(script.Parent.SquadContractType)

local Cryo = require(parent.Cryo)

local function makeSquadContract(p)
	return Cryo.Dictionary.union(DefaultSquadContract, p)
end

return makeSquadContract