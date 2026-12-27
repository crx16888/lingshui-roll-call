"""Embed two subsets with new family names so a clean Windows/Linux machine can read every caption."""
from pathlib import Path
import argparse
from fontTools import subset
from fontTools.ttLib import TTFont
root=Path(__file__).resolve().parents[1]
base=root/'game'
dest=base/'art/type'
dest.mkdir(parents=True,exist_ok=True)
ap=argparse.ArgumentParser()
ap.add_argument("--source",type=Path,default=Path.home()/"Library/Fonts")
chars=set(range(32,127))
chars.update(range(0x3000,0x3040))
chars.update(range(0xff01,0xff5f))
chars.update(map(ord,"©　↗←↑→↓↖↘↙–—…·×÷±°√△○●□■◆◇▸▪▶◀「」『』—～『』《》＂粤語四川話东北话普通话分享版广播放送人声试听片段配音字幕跟随沿用转写关剧情选择切换临时电台应答播放档案角色合成保留口音预览设置温馨提示音轨加载缺失返听残留站点进度调频启用恢复本局键盘可互动发车前后下一句覆盖听不懂数字播放间隙距离开默认支持窗口鼠标警告不代表方言发音来自录制演绎游戏还原风格供体验各地模拟蓝色功能按键方框战斗可回到任务存档应用测试语言共条句返回保存频道台词切至上一段放映启听角色快捷按钮轮换方案增益未实测系统下载菜单压缩包请手动解压选择资料意外退出有一定区别人工校对调试位置常用口语体验文件"))
for path in list((base/'code').rglob('*.gd'))+list((base/'winter').rglob('*.gd'))+list((base/'winter').rglob('*.json'))+[base/'audio/voice.json',base/'radio/lines.json']:
 chars.update(map(ord,path.read_text()))
chars={c for c in chars if c>=32}
fonts=ap.parse_args().source
for variant in ('Regular','Bold'):
 font=TTFont(fonts/f'NotoSansCJKsc-{variant}.otf',recalcTimestamp=False)
 names=font['name']
 print(variant, names.getDebugName(5), 'original copyright', names.getDebugName(0))
 glyphs=set(font.getBestCmap())
 missing=''.join(chr(i) for i in sorted(chars-glyphs) if i>=0x4e00)
 if missing:print('Check',missing)
 opt=subset.Options()
 opt.name_IDs=[0,1,2,3,4,5,6,13,14];opt.name_legacy=True
 opt.layout_features=['kern','liga','locl'];opt.recalc_timestamp=False
 sub=subset.Subsetter(options=opt);sub.populate(unicodes=chars);sub.subset(font)
 ps='LingshuiUI-'+variant
 for rec in list(font['name'].names):
  vals={1:'Lingshui UI',2:variant,3:ps+' Game Subset 02',4:'Lingshui UI '+variant,6:ps,16:'Lingshui UI',17:variant}
  if rec.nameID in vals:rec.string=vals[rec.nameID].encode(rec.getEncoding())
 if 'CFF ' in font:
  table=font['CFF '].cff
  table.fontNames[0]=ps
  top=table.topDictIndex[0];top.FullName='Lingshui UI '+variant;top.FamilyName='Lingshui UI'
  if hasattr(top,'CIDFontName'):top.CIDFontName=ps
 out=dest/(variant.lower()+'.otf')
 font.save(out)
 f=TTFont(out)
 assert (chars&glyphs).issubset(f.getBestCmap())
 print(ps,len(f.getBestCmap()),out.stat().st_size)
