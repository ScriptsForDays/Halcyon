-- Access tiers: which tier the player holds and what each locked thing says.
-- Window.luau copies these methods onto every window.

local Tiers = {}

function Tiers:HasTier(name)
	local access = self.access
	if name == nil then
		return true
	end
	local rank = table.find(access.Tiers, name)
	if not rank then
		if not access.Keyless then
			warn(`[Halcyon] Tier "{name}" is not one of this window's tiers, so what it gates stays locked.`)
		end
		return false
	end
	return access.Rank >= rank
end

-- True when the player holds a paid tier or one ranked above it.
function Tiers:IsPaid()
	local access = self.access
	return access.PaidRank ~= nil and access.Rank >= access.PaidRank
end

-- `requirement` is a tier name, or true for "any paid tier".
function Tiers:allows(requirement)
	if requirement == true then
		return self:IsPaid()
	end
	return self:HasTier(requirement)
end

function Tiers:applyGate(handle, requirement)
	-- A row whose executor functions are missing stays locked whatever the tier.
	if handle.MissingText then
		handle:Lock(handle.MissingText, "wrench")
		return
	end
	if self:allows(requirement) then
		handle:Unlock()
		return
	end
	local wording = self:lockWording(requirement, handle.LockText, handle.LockHint)
	handle:Lock(wording, if requirement == true then "crown" else "lock", handle.QuietLock)
end

-- The wording and the hint for a lock: the row's or section's own text if
-- it has any, otherwise the window's.
function Tiers:lockWording(requirement, ownText, ownHint)
	local paid = requirement == true
	local wording = ownText
	if not wording and paid then
		wording = self.paidLockText
	elseif not wording then
		wording = string.gsub(self.lockText, "{tier}", function()
			return requirement
		end)
	end
	return wording, ownHint or (if paid then self.paidLockHint else self.lockHint)
end

function Tiers:gate(handle, requirement)
	self.gated[handle] = requirement
	handle.scope:add(function()
		self.gated[handle] = nil
	end)
	if not self:allows(requirement) then
		self:applyGate(handle, requirement)
	end
end

function Tiers:applyGates()
	for handle, requirement in self.gated do
		self:applyGate(handle, requirement)
	end
	for _, section in self.lockedSections do
		section:refreshLock()
	end
end

function Tiers:GetTier()
	return self.access.Tier
end

-- Seconds until the player's key expires, or nil when it does not.
function Tiers:GetKeyExpiry()
	local expires = self.access.ExpiresAt
	return if expires then math.max(expires - os.time(), 0) else nil
end

-- Moves the player to another tier and unlocks or locks what it gates.
function Tiers:SetTier(name)
	local access = self.access
	local rank = table.find(access.Tiers, name)
	if not rank then
		return false
	end
	access.Tier, access.Rank = name, rank
	self:applyGates()
	self:buildNav()
	return true
end

-- Changes the wording on locked rows: `text` for tier locks ("{tier}" is
-- replaced by the tier's name) and `paidText` for paid-only locks.
function Tiers:SetLockText(text, paidText)
	self.lockText = text or self.lockText
	self.paidLockText = paidText or self.paidLockText
	self:applyGates()
end

-- Changes the second line on locked sections: `hint` for tier locks and
-- `paidHint` for paid-only locks. An empty string removes the line.
function Tiers:SetLockHint(hint, paidHint)
	if hint ~= nil then
		self.lockHint = hint
	end
	if paidHint ~= nil then
		self.paidLockHint = paidHint
	end
	self:applyGates()
end

-- Visibility ----------------------------------------------------------------

return Tiers
