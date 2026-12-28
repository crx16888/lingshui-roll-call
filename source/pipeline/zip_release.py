"""Package only exported binaries and public notices, never the work directory or a profile."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED, ZIP_STORED
import argparse,hashlib,re
root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('stage',type=Path)
parser.add_argument('dest',type=Path)
args=parser.parse_args()
version=re.search(r'config/version="([.0-9]+)"',(root/'game/project.godot').read_text())[1]
launch={
'macOS-Universal':('macOS 13 或更新版本，支持 Apple 芯片与 Intel','解压后双击「凌水·晚点名.app」。可将应用拖到「应用程序」文件夹。\n应用仅做本地临时签名，未获得 Apple 公证。若系统提示无法验证开发者，可直接打开下方网页版。\nApple 关于应用安全的说明 https://support.apple.com/zh-cn/102445'),
'Windows-x64':('Windows 10 / 11，64 位 x86 电脑','先在压缩包上右键，选择「全部提取」。打开解压后的文件夹，双击 Lingshui.exe。\n请把 Lingshui.exe 与 Lingshui.pck 放在一起。程序未用商业证书签名。\n若系统提示来源未知或设备限制运行，可直接在浏览器中打开下方链接。'),
'Linux-x64':('64 位 Linux，x86_64 图形桌面','完整解压。启动 Lingshui.x86_64，保持同目录的 Lingshui.pck 文件不动。\n如果文件管理器未保留运行权限，可在解压目录运行 chmod +x Lingshui.x86_64 后执行 ./Lingshui.x86_64。')
}
def helpfile(osname):
 target,how=launch[osname]
 return f"""凌水 · 晚点名    /    LINGSHUI ROLL CALL    {version}
{target}

{how}

网页版和其他系统下载
https://crx16888.github.io/lingshui-roll-call/
https://github.com/crx16888/lingshui-roll-call/releases/tag/v{version}

新功能    镜头之外
标题页按 K 再按 8，可直接看沈弦。按 R 看回眸微笑，按 G 切换扫描长裙和风衣。长裙是拍照姿势，走动时会换回风衣。空格让她走动或停下，Tab 换人，V 看带口型的字幕台词（沈弦暂无独立录音），B 开关景深。此处不改剧情存档。
按 Q / E 环绕，F 切焦距，Y 变表情，T 换姿势，B 切景深（中、高画质），J 保存，Esc 返回。

01    冬季扩展篇《考完见》
在标题页按 K，或点击右侧「考完见」。按 1–5 选章，各章进度单独保存。
第一次玩，建议从「再背一遍」开始。穿过雪地进入一馆，找到 201 门外的公告。
到四楼给录音笔充电前，别忘了去窗边看看。

想和朋友吃份煎饼、下盘棋、逛逛西门外？右侧「日常与番外」有八段无战斗短篇。
标题页按 K 再按 7 去海滨摄影展，和林夏、沈弦、许棠一起拍照。三次选片后可约一人喝杯热饮。
按 Q / E 环绕，C 回正，F 切镜头，T 换姿势，Y 换表情，J 存照片，空格选入展览。集体照可用 Tab 换人。
标题页按 K 再按 6 直接前往星海湾。海边合影时可选择单人、双人、四人构图，按 Q / E 转动机位、F 切镜头、J 留影。
想安静地玩完五章，可以在冬季章节页左下角把战斗切换成「安静收听」。

靠近目标按 E 或回车互动，数字键选对白。非战斗时按 X 自动走向任务点。
F 使用手持物品，H 隐藏或显示界面，R 阅读附近的金色光点。暂停后可翻看已收集的手记。
找不到路时按 Esc，选「就近到达任务点」。按 J 可在非战斗探索时留影。
在广播站拍合照，设好十秒自拍后跑到伙伴中间，也可以选择「直接入镜」。

02    广播和配音
冬季篇同伴使用普通话，部分对白仅有字幕。以下方言选项用于原作广播。
标题页按 L，或点击右上角「广播语言」。按数字 1、2、3、4 选择普通话、东北话、四川话、粤语。
左右方向键换角色，空格试听，Tab 切换字幕，回车或 Esc 保存返回。游戏中可按 Esc 进入设置再切换。
70 句剧情均配有四套文字。普通话和四川话各有 70 句语音，东北话 65 句，粤语 59 句。
东北话开头 5 句、粤语桥上后 4 句与银杏路 7 句沿用普通话。合成配音存在口音和读音差异。

03    原作的第一次行动
标题页点「开始行动」。第一次可以把难度调成「轻松」。
看左上角任务，跟橙色菱形到主楼台阶，靠近备用电芯，按住 E 取回。
按 Q 投掷录音信标引开感染体。回到电台，按住 E 直到应答结束。
收到第一声应答就能撤离，接齐三人可以听到完整点名。接通电台会自动保存。

04    键鼠操作
W A S D 移动　 Shift 跑　 空格跳　 鼠标转向
左键射击　 右键瞄准　 R 换弹　 1 / 2 / 3 换武器　 V 推击　 G 转身
Q 信标　 Esc 暂停　 F11 全屏
原作长按 E 互动，按 F 开手电，按 M 查看地图。冬季篇按屏幕提示操作。
在「设置」里可自定义按键、调节画质、弱化强光和镜头晃动。

05    逛校园
原作四章剧情可以任选。另有「末班车」六站任务、「最后一圈」计时挑战和生存模式。
只想看校园，可以点「校园漫游」，Tab 切换飞行和步行，T 换时间，左键留影。
「地标漫游」能走进伯川图书馆中庭。也可以按 F 在当前位置进入生存战斗。

游戏为离线单人体验，存档仅存在当前设备。桌面包无需联网或安装游戏引擎。
故事与人物完全虚构。校园建筑和街道经过简化，室内布置按剧情设计，广播制作间为虚构场景。
本作独立制作，与学校及原模型作者无隶属或背书关系。
含感染体、射击、突然出现的敌人与光闪效果。游戏场景及第三方素材署名见 Credits 文件夹。
"""
dest=args.dest
dest.mkdir(exist_ok=True,parents=True)
lines=[]
for osname in ('Windows-x64','macOS-Universal','Linux-x64'):
 folder=args.stage/osname
 stem='Lingshui-'+version+'-'+osname
 archive=dest/(stem+'.zip')
 sources={}
 for p in sorted((root/'licenses').iterdir()):
  if p.suffix in ('.md','.txt') and not p.name.startswith('.'):sources['Credits/'+p.name]=p
 if osname.startswith('macOS'):
  app=folder/'凌水·晚点名.app'
  assert (app/'Contents/Info.plist').exists()
  for p in sorted(app.rglob('*')):
   assert not p.is_symlink()
   if p.is_file() and not p.name.startswith('.'):sources[str(p.relative_to(folder))]=p
 else:
  for f in ['Lingshui.pck','Lingshui.exe' if osname.startswith('Windows') else 'Lingshui.x86_64']:sources[f]=folder/f
 with ZipFile(archive,'w',compression=ZIP_DEFLATED,compresslevel=6) as z:
  z.writestr(stem+'/开始游戏.txt',helpfile(osname).replace('\n','\r\n').encode('utf-8-sig'))
  for rel,p in sources.items():
   if p.is_symlink() or not p.is_file():raise RuntimeError(str(p))
   assert not rel.startswith('/') and '..' not in rel and not rel.endswith(('.cfg','.dat','.log','.blend','.gd','.env'))
   b=p.read_bytes()
   # Engine templates contain delimiter strings used by their bundled TLS library.
   assert not re.search(rb'-----BEGIN [ A-Z]{0,16}PRIVATE KEY-----[\r\n]+[a-zA-Z0-9+/=\r\n]{20,}',b),p.name
   for token in [b'file:///'+b'Users/',b'/Documents/'+b'codex/',b'github_'+b'pat_',b'gh'+b'p_',b'Bearer '+b'sk-']:
    assert token not in b,(p.name,token)
   z.write(p,stem+'/'+rel)
 with ZipFile(archive) as z:assert z.testzip()==None
 with archive.open('rb') as f:digest=hashlib.file_digest(f,'sha256').hexdigest()
 print(archive.name,archive.stat().st_size,digest,flush=True)
 lines.append(digest+'  '+archive.name)
(dest/'SHA256SUMS.txt').write_text('\n'.join(sorted(lines))+'\n')
