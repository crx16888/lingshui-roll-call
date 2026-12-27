"""Omit named third-party marks from the game meshes. Retain plain walls, steps and masonry."""
import re
EXCLUDED=re.compile(r"校徽|题字|落款|书法|校名\s*·|竖式匾额|\bDUT\b|庭院标识|装饰字|签名|烤漆字|铭牌|双语字牌|字标|刻字|印章",re.I)
def has_mark(name):
    return EXCLUDED.search(name) is not None
