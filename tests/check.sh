#!/bin/sh
# Every Lua file compiles, and no function writes or reads a global by accident.
set -e
cd "$(dirname "$0")/.."
allowed='^(_G|CreateFrame|C_[A-Za-z]+|Wuber2DB|Wuber2CharDB|SLASH_WUBERTWO[12]|SlashCmdList|UIParent|UISpecialFrames|Minimap|GameTooltip|ERR_TRADE_COMPLETE|UNKNOWNOBJECT|Get[A-Z][A-Za-z]+|Is[A-Z][A-Za-z]+|Unit[A-Z][A-Za-z]+|InCombatLockdown|JoinTemporaryChannel|hooksecurefunc|issecretvalue|date|assert|ipairs|math|next|pairs|pcall|print|select|setmetatable|string|table|tonumber|tostring|type|unpack)$'
find Wuber2 -name '*.lua' | while read -r file; do
	bad=$(luac5.1 -l -p "$file" | grep -E 'ETGLOBAL' | awk '{print $NF}' | sort -u | grep -vE "$allowed" || true)
	if [ -n "$bad" ]; then echo "$file: unknown globals: $bad"; exit 1; fi
done
echo "syntax and globals: fine"
