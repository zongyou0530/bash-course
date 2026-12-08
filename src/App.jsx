import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { marked } from 'marked';
import DOMPurify from 'dompurify';
import hljs from 'highlight.js';
import { Search, RefreshCw, House, Folder, FileCode2, FileText, ChevronRight, ArrowLeft, Copy, CalendarDays, X, AlertTriangle, LoaderCircle } from 'lucide-react';
import FoldText from './components/text/FoldText.jsx';
import ShapeWaves from './components/backgrounds/ShapeWaves.jsx';
import AnimatedList from './components/lists/AnimatedList.jsx';
import OptionWheel from './components/selection/OptionWheel.jsx';

const OWNER = 'zongyou0530';
const REPO = 'bash-course';
const BRANCHES = ['main', 'master'];
const API_BASE = `https://api.github.com/repos/${OWNER}/${REPO}`;
const RAW_BASE = `https://raw.githubusercontent.com/${OWNER}/${REPO}`;
const HIDDEN_ROOT_FILES = new Set([
  'index.html','README.md','package.json','package-lock.json','vite.config.js',
  'favicon.png.png','apple-touch-icon.png','liquid-glass.js'
]);
const HIDDEN_PREFIXES = ['src/','public/','.github/','node_modules/','dist/'];

const extension = path => {
  const name = path.split('/').pop().toLowerCase();
  if (name === 'makefile' || name === 'dockerfile') return name;
  const dot = name.lastIndexOf('.');
  return dot > 0 ? name.slice(dot + 1) : '';
};
const isHidden = path => (!path.includes('/') && HIDDEN_ROOT_FILES.has(path)) ||
  HIDDEN_PREFIXES.some(prefix => path.startsWith(prefix)) ||
  path.split('/').some(part => part.startsWith('.'));
const isTextFile = file => new Set([
  'sh','bash','zsh','md','markdown','txt','log','js','mjs','cjs','ts','tsx','jsx',
  'py','html','htm','css','json','xml','svg','yml','yaml','c','h','cpp','hpp',
  'java','go','rs','sql','csv','ini','conf','toml','makefile','dockerfile'
]).has(extension(file.path)) && (file.size || 0) <= 1024 * 1024;
const languageFor = file => ({
  sh:'bash',bash:'bash',zsh:'bash',md:'markdown',markdown:'markdown',
  js:'javascript',mjs:'javascript',cjs:'javascript',ts:'typescript',tsx:'typescript',
  jsx:'javascript',py:'python',html:'xml',htm:'xml',svg:'xml',yml:'yaml',yaml:'yaml',
  json:'json',css:'css',xml:'xml',c:'c',h:'c',cpp:'cpp',hpp:'cpp',java:'java',
  go:'go',rs:'rust',sql:'sql',txt:'plaintext',log:'plaintext',csv:'plaintext',
  makefile:'makefile',dockerfile:'dockerfile'
}[extension(file.path)] || 'plaintext');
const fileGlyph = file => file.type === 'tree' ? '▰' : ({
  sh:'⌘',bash:'⌘',zsh:'⌘',md:'▤',markdown:'▤',py:'蛇',js:'⌁',ts:'⌁',
  json:'{}',html:'◇',css:'◈',pdf:'▧',png:'▧',jpg:'▧',jpeg:'▧',zip:'▣'
}[extension(file.path)] || '·');
const sizeLabel = size => size < 1024 ? `${size} B` : size < 1048576 ? `${(size/1024).toFixed(1)} KB` : `${(size/1048576).toFixed(1)} MB`;

export default function App() {
  const [branch, setBranch] = useState('main');
  const [files, setFiles] = useState([]);
  const [currentPath, setCurrentPath] = useState('');
  const [currentFile, setCurrentFile] = useState(null);
  const [fileText, setFileText] = useState('');
  const [loading, setLoading] = useState(true);
  const [fileLoading, setFileLoading] = useState(false);
  const [status, setStatus] = useState('連線中');
  const [statusState, setStatusState] = useState('pending');
  const [query, setQuery] = useState('');
  const [results, setResults] = useState(null);
  const [toast, setToast] = useState('');
  const [wheelOpen, setWheelOpen] = useState(false);
  const [wheelAnchorStartY, setWheelAnchorStartY] = useState(110);
  const [introVisible, setIntroVisible] = useState(false);
  const [introLeaving, setIntroLeaving] = useState(false);
  const dateLayoutRef = useRef(null);
  const introTimers = useRef({ exit: null, remove: null, fallback: null });
  const cache = useRef(new Map());
  const requestId = useRef(0);
  const toastTimer = useRef(null);

  const showToast = useCallback(message => {
    setToast(message);
    clearTimeout(toastTimer.current);
    toastTimer.current = setTimeout(() => setToast(''), 2300);
  }, []);

  const finishIntro = useCallback(() => {
    const timers = introTimers.current;
    clearTimeout(timers.exit);
    clearTimeout(timers.remove);
    clearTimeout(timers.fallback);
    timers.exit = setTimeout(() => setIntroLeaving(true), 3400);
    timers.remove = setTimeout(() => setIntroVisible(false), 4150);
  }, []);

  const loadRepository = useCallback(async () => {
    requestId.current++;
    setLoading(true);
    setStatus('連線中');
    setStatusState('pending');
    let lastError;
    for (const candidate of BRANCHES) {
      try {
        const response = await fetch(`${API_BASE}/git/trees/${candidate}?recursive=1`, {
          headers: { Accept: 'application/vnd.github+json' }
        });
        if (!response.ok) throw new Error(`GitHub API 回應錯誤：${response.status}`);
        const data = await response.json();
        const nextFiles = data.tree
          .filter(item => item.type === 'blob' && !isHidden(item.path))
          .map(item => ({ path:item.path, name:item.path.split('/').pop(), size:item.size || 0, type:'blob' }))
          .sort((a,b) => a.path.localeCompare(b.path, 'zh-Hant', { numeric:true }));
        setBranch(candidate);
        setFiles(nextFiles);
        setCurrentPath('');
        setCurrentFile(null);
        setFileText('');
        setResults(null);
        cache.current.clear();
        setStatus('已連線');
        setStatusState('online');
        setLoading(false);
        return;
      } catch (error) { lastError = error; }
    }
    setStatus('連線失敗');
    setStatusState('offline');
    setLoading(false);
    showToast(lastError?.message || '無法取得 GitHub 檔案資料');
  }, [showToast]);

  useEffect(() => { loadRepository(); }, [loadRepository]);

  useEffect(() => {
    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
    setIntroLeaving(false);
    setIntroVisible(true);
    return () => {
      clearTimeout(introTimers.current.exit);
      clearTimeout(introTimers.current.remove);
      clearTimeout(introTimers.current.fallback);
    };
  }, []);

  useEffect(() => {
    if (!introVisible) return;
    const root = document.querySelector('.intro-waves .shape-waves');
    let observer;

    const onReady = () => {
      if (root?.dataset.ready !== 'true') return;
      observer?.disconnect();
      finishIntro();
    };

    onReady();
    if (root?.dataset.ready !== 'true' && root) {
      observer = new MutationObserver(onReady);
      observer.observe(root, { attributes: true, attributeFilter: ['data-ready'] });
    }

    // A slow or unsupported GPU must not leave the opening screen covering the site forever.
    introTimers.current.fallback = setTimeout(() => {
      observer?.disconnect();
      setIntroLeaving(true);
      introTimers.current.remove = setTimeout(() => setIntroVisible(false), 750);
    }, 6500);
    return () => {
      observer?.disconnect();
      clearTimeout(introTimers.current.fallback);
    };
  }, [introVisible, finishIntro]);

  const getFolderItems = useCallback(path => {
    const prefix = path ? `${path}/` : '';
    const children = new Map();
    files.forEach(file => {
      if (!file.path.startsWith(prefix)) return;
      const rest = file.path.slice(prefix.length);
      if (!rest) return;
      const slash = rest.indexOf('/');
      if (slash >= 0) {
        const name = rest.slice(0, slash);
        const folderPath = prefix + name;
        if (!children.has(folderPath)) children.set(folderPath, { name, path:folderPath, type:'tree' });
      } else children.set(file.path, file);
    });
    return [...children.values()].sort((a,b) => {
      if (a.type !== b.type) return a.type === 'tree' ? -1 : 1;
      return a.name.localeCompare(b.name, 'zh-Hant', { numeric:true });
    });
  }, [files]);

  const rootFolders = useMemo(() => getFolderItems('').filter(item => item.type === 'tree'), [getFolderItems]);
  const dateFolders = useMemo(() => rootFolders.filter(item => /^\d{4}[.-]\d{2}[.-]\d{2}/.test(item.name)), [rootFolders]);
  const wheelFolders = dateFolders.length ? dateFolders : rootFolders;
  const currentFolder = currentPath ? currentPath.split('/')[0] : '';
  const lessonFiles = useMemo(
    () => currentFolder ? getFolderItems(currentFolder).filter(item => item.type === 'blob') : [],
    [currentFolder, getFolderItems]
  );
  const lessonFileNames = useMemo(() => lessonFiles.map(file => file.name), [lessonFiles]);
  const dateListItems = useMemo(
    () => dateFolders.map(folder => ({ id: folder.path, title: folder.name, path: folder.path })),
    [dateFolders]
  );

  const fetchFile = useCallback(async file => {
    if (cache.current.has(file.path)) return cache.current.get(file.path);
    if (!isTextFile(file)) throw new Error('此檔案不是支援預覽的文字檔，或檔案大小超過 1 MB。');
    const url = `${RAW_BASE}/${encodeURIComponent(branch)}/${file.path.split('/').map(encodeURIComponent).join('/')}`;
    const promise = fetch(url).then(response => {
      if (!response.ok) throw new Error(`讀取檔案失敗：${response.status}`);
      return response.text();
    });
    cache.current.set(file.path, promise);
    try {
      const text = await promise;
      cache.current.set(file.path, text);
      return text;
    } catch (error) {
      cache.current.delete(file.path);
      throw error;
    }
  }, [branch]);

  const openFile = useCallback(async file => {
    const id = ++requestId.current;
    setCurrentFile(file);
    setCurrentPath(file.path.includes('/') ? file.path.slice(0, file.path.lastIndexOf('/')) : '');
    setResults(null);
    setFileText('');
    setFileLoading(true);
    try {
      const text = await fetchFile(file);
      if (id !== requestId.current) return;
      setFileText(text);
    } catch (error) {
      if (id !== requestId.current) return;
      setFileText(`無法預覽這個檔案\n\n${error.message || '讀取檔案時發生錯誤。'}`);
    } finally {
      if (id === requestId.current) setFileLoading(false);
    }
  }, [fetchFile]);

  const openFolder = path => {
    requestId.current++;
    setCurrentPath(path);
    setCurrentFile(null);
    setFileText('');
    setResults(null);
    setQuery('');
  };

  const handleDateSelect = (item, index) => {
    const layout = dateLayoutRef.current;
    const selectedRow = layout?.querySelector(`.animated-list__item[data-index="${index}"]`);
    const layoutRect = layout?.getBoundingClientRect();
    const rowRect = selectedRow?.getBoundingClientRect();
    const startY = rowRect && layoutRect
      ? rowRect.top + rowRect.height / 2 - layoutRect.top
      : 110;
    setWheelAnchorStartY(Math.max(18, Math.min(startY, 310)));
    openFolder(item.path);
    setWheelOpen(true);
  };

  const restoreDateList = () => {
    requestId.current++;
    setWheelOpen(false);
    setCurrentFile(null);
    setFileText('');
    setFileLoading(false);
    setResults(null);
  };

  const copyText = async text => {
    try {
      await navigator.clipboard.writeText(text);
      showToast('已複製到剪貼簿');
    } catch {
      const area = document.createElement('textarea');
      area.value = text;
      document.body.appendChild(area);
      area.select();
      const ok = document.execCommand('copy');
      area.remove();
      showToast(ok ? '已複製到剪貼簿' : '複製失敗，請檢查瀏覽器權限');
    }
  };

  const searchAll = useCallback(async value => {
    const term = value.trim().toLowerCase();
    if (!term) { setResults(null); return; }
    const id = ++requestId.current;
    const matches = files.filter(file => file.path.toLowerCase().includes(term) || file.name.toLowerCase().includes(term))
      .map(file => ({ file, snippet:'', matchedBy:'檔名或路徑' }));
    const map = new Map(matches.map(item => [item.file.path, item]));
    const searchable = files.filter(isTextFile);
    let cursor = 0;
    const worker = async () => {
      while (cursor < searchable.length) {
        if (id !== requestId.current) return;
        const file = searchable[cursor++];
        if (map.has(file.path)) continue;
        try {
          const text = await fetchFile(file);
          if (text.toLowerCase().includes(term)) {
            const index = text.toLowerCase().indexOf(term);
            const snippet = text.slice(Math.max(0,index-65), Math.min(text.length,index+term.length+105)).replace(/\s+/g,' ').trim();
            map.set(file.path, { file, snippet:`${index>65?'…':''}${snippet}${index+term.length+105<text.length?'…':''}`, matchedBy:'內容符合' });
          }
        } catch {}
      }
    };
    await Promise.all(Array.from({length:Math.min(8,searchable.length)},worker));
    if (id === requestId.current) setResults([...map.values()].sort((a,b)=>a.file.path.localeCompare(b.file.path,'zh-Hant',{numeric:true})));
  }, [files, fetchFile]);

  useEffect(() => {
    const timer = setTimeout(() => {
      if (query.trim()) searchAll(query);
      else { requestId.current++; setResults(null); }
    }, 300);
    return () => clearTimeout(timer);
  }, [query, searchAll]);

  useEffect(() => {
    const onKey = event => {
      const target = event.target;
      const typing = target instanceof HTMLInputElement || target instanceof HTMLTextAreaElement || target?.isContentEditable;
      if (event.key === '/' && !typing && !event.ctrlKey && !event.metaKey && !event.altKey) {
        event.preventDefault();
        document.getElementById('course-search')?.focus();
      }
      if (event.key === 'Escape') {
        if (wheelOpen) setWheelOpen(false);
        else if (document.activeElement?.id === 'course-search') setQuery('');
      }
    };
    document.addEventListener('keydown', onKey);
    return () => document.removeEventListener('keydown', onKey);
  }, [wheelOpen]);

  const breadcrumbs = useMemo(() => {
    const parts = currentPath ? currentPath.split('/') : [];
    const entries = [{label:'根目錄',path:''}];
    let path = '';
    parts.forEach(part => { path = path ? `${path}/${part}` : part; entries.push({label:part,path}); });
    return entries;
  }, [currentPath]);

  const folderItems = useMemo(() => getFolderItems(currentPath), [getFolderItems,currentPath]);
  const htmlContent = useMemo(() => {
    if (!currentFile || !fileText || ['md','markdown'].includes(extension(currentFile.path))) return '';
    try {
      return hljs.highlightAuto(fileText).value;
    } catch { return fileText.replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c])); }
  }, [currentFile,fileText]);
  const markdownHtml = useMemo(() => {
    if (!currentFile || !fileText || !['md','markdown'].includes(extension(currentFile.path))) return '';
    marked.setOptions({gfm:true,breaks:true});
    return DOMPurify.sanitize(marked.parse(fileText), {USE_PROFILES:{html:true}});
  }, [currentFile,fileText]);

  const renderFolderItem = (item,index) => {
    const folder = item.type === 'tree';
    return (
      <button className="file-row" key={item.path} style={{animationDelay:`${Math.min(index*28,280)}ms`}}
        onClick={() => folder ? openFolder(item.path) : openFile(item)}>
        <span className="file-glyph">{fileGlyph(item)}</span>
        <span className="file-info">
          <span className="file-name">{item.name}</span>
          <span className="file-meta">{folder ? '資料夾' : `${extension(item.path).toUpperCase() || 'FILE'} · ${sizeLabel(item.size)}`}</span>
        </span>
        <ChevronRight size={18} className="file-arrow" />
      </button>
    );
  };

  const heading = currentFile ? currentFile.name : (currentPath ? currentPath.split('/').pop() : '課程檔案');
  const subheading = currentFile ? currentFile.path : currentPath || '選擇日期或資料夾，瀏覽課程內容。';
  const selectedDateParts = /^(\d{4})[.-](\d{2})[.-](\d{2})/.exec(currentFolder);
  const isMarkdown = currentFile && ['md','markdown'].includes(extension(currentFile.path));

  return (
    <div className="site-shell">
      <div className="ambient ambient-a" /><div className="ambient ambient-b" />
      <div className="app-shell">
        <header className="hero">
          <div className="hero-top">
            <div className="hero-mark">BASH COURSE</div>
            <div className="hero-tools">
              <div className={`connection ${statusState}`}><i />{status}</div>
              <button className="icon-button" onClick={loadRepository} title="重新載入" aria-label="重新載入"><RefreshCw size={16}/></button>
            </div>
          </div>
          <div className="hero-title">
            <span className="hero-cn">計算機實務與應用</span>
            <h1><FoldText text="Bash Course" splitBy="char" hinge="top" foldStyle="paper" duration={0.7} stagger={0.045} fontSize="clamp(3.4rem, 9vw, 7rem)" fontWeight={800} color="#eeeeee" hoverRefold refoldRadius={190} refoldAngle={32}/></h1>
          </div>
          <div className="search-row">
            <Search size={17} />
            <input id="course-search" value={query} onChange={e=>setQuery(e.target.value)} placeholder="搜尋檔案或程式碼" autoComplete="off" />
            {query ? <button className="clear-search" onClick={()=>setQuery('')} aria-label="清除搜尋"><X size={16}/></button> : <kbd>/</kbd>}
          </div>
        </header>

        <main className="workspace">
          <aside className="date-panel">
            <div className="panel-heading"><span>課程日期</span></div>
            {loading ? <div className="loading"><LoaderCircle className="spin" size={18}/></div> :
              dateFolders.length ? (
                <div ref={dateLayoutRef} className={`date-layout ${wheelOpen ? 'is-wheel-open' : ''}`}>
                  <div className={`date-list-wrap ${wheelOpen ? 'is-collapsed' : ''}`}>
                    <AnimatedList
                      items={dateListItems}
                      onItemSelect={handleDateSelect}
                      renderItem={(item, index, isSelected) => (
                        <button
                          type="button"
                          className="date-item-button"
                          aria-label={`選擇課程日期 ${item.title}`}
                          aria-pressed={isSelected}
                          onClick={event => {
                            event.stopPropagation();
                            handleDateSelect(item, index);
                          }}
                        >
                          {item.title}
                        </button>
                      )}
                      initialSelectedIndex={-1}
                      selectOnHover={false}
                      enableArrowNavigation
                      animation="pop"
                      animateOnce={false}
                      stagger={0.075}
                      showGradients
                      fadeSize={42}
                      displayScrollbar
                      frame
                      theme="dark"
                      width="100%"
                      maxHeight={244}
                      gap={9}
                      radius={12}
                      style={{
                        '--al-frame': 'rgba(255,255,255,.025)',
                        '--al-frame-edge': 'rgba(255,255,255,.14)',
                        '--al-frame-highlight': 'rgba(255,255,255,.065)',
                        '--al-frame-shadow': '0 16px 36px -24px rgba(0,0,0,.8)',
                        '--al-tile': 'rgba(255,255,255,.018)',
                        '--al-tile-edge': 'rgba(255,255,255,.08)',
                        '--al-tile-highlight': 'rgba(255,255,255,.055)',
                        '--al-tile-shadow': '0 4px 12px -8px rgba(0,0,0,.65)',
                        '--al-ink': '#e8e8e8',
                        '--al-muted': '#858585',
                        '--al-thumb': 'rgba(255,255,255,.28)',
                        '--al-ring': 'rgba(255,255,255,.28)',
                        '--al-ring-fill': 'rgba(255,255,255,.045)'
                      }}
                    />
                  </div>

                  <div
                    className={`date-wheel-view ${wheelOpen ? 'is-open' : ''}`}
                    aria-hidden={!wheelOpen}
                    style={{ '--anchor-start-y': `${wheelAnchorStartY}px` }}
                  >
                    <div className="date-wheel-anchor">
                      <span className="date-anchor-label">課程日期</span>
                      <strong className="date-anchor-day">{selectedDateParts?.[3] || '—'}</strong>
                      <span className="date-anchor-meta">
                        {selectedDateParts ? `${selectedDateParts[1]}.${selectedDateParts[2]}` : currentFolder}
                      </span>
                      <i className="date-anchor-node" aria-hidden="true" />
                    </div>
                    <div className="wheel-inline" aria-label="選擇課程檔案">
                      {wheelOpen && lessonFiles.length ? (
                        <OptionWheel
                          key={currentFolder}
                          items={lessonFileNames}
                          defaultSelected={0}
                          onSelect={index => {
                            const selected = lessonFiles[index];
                            if (selected) openFile(selected);
                          }}
                          textColor="#777777"
                          activeColor="#f4f4f4"
                          side="left"
                          fontSize={0.92}
                          spacing={2.2}
                          curve={0.58}
                          tilt={7}
                          blur={0}
                          fade={0.22}
                          minOpacity={0.1}
                          smoothing={85}
                          inset={54}
                          draggable
                          loop={false}
                        />
                      ) : wheelOpen ? <div className="wheel-empty">這堂課沒有可選檔案</div> : null}
                    </div>
                    <button
                      className="restore-date-list"
                      type="button"
                      onClick={restoreDateList}
                      tabIndex={wheelOpen ? 0 : -1}
                      aria-hidden={!wheelOpen}
                    >
                      <ArrowLeft size={14} />
                      喚回日期選單
                    </button>
                  </div>
                </div>
              ) : <div className="date-fallback">{rootFolders.length ? '沒有日期資料夾' : '尚無課程資料夾'}</div>}
          </aside>

          <section className="panel glass content-panel">
            <div className="content-heading">
              <div className="content-heading-main">
                <div className="kicker">{currentFile ? 'FILE / PREVIEW' : 'DIRECTORY / BROWSE'}</div>
                <h2>{heading}</h2><p>{subheading}</p>
              </div>
              <div className="content-actions">
                {currentPath && <button className="small-button" onClick={()=>openFolder(currentPath.includes('/')?currentPath.slice(0,currentPath.lastIndexOf('/')):'')}><ArrowLeft size={14}/> 上層</button>}
                {currentFile && <button className="small-button primary" onClick={()=>copyText(fileText)} disabled={!fileText}><Copy size={14}/> 複製</button>}
              </div>
            </div>
            <nav className="breadcrumbs">
              {breadcrumbs.map((crumb,index)=><span key={crumb.path} className="crumb-group">{index>0&&<b>/</b>}<button className={index===breadcrumbs.length-1?'current':''} onClick={()=>openFolder(crumb.path)}>{crumb.label}</button></span>)}
            </nav>
            <div className="main-content">
              {loading ? <div className="empty"><LoaderCircle className="spin" size={24}/><span>正在載入課程檔案……</span></div> :
                results ? (
                  <div className="results">
                    <div className="results-label">找到 {results.length} 個符合項目</div>
                    {results.map(({file,snippet,matchedBy})=><button className="result-card" key={file.path} onClick={()=>openFile(file)}>
                      <span className="file-glyph">{fileGlyph(file)}</span><span className="result-main"><strong>{file.name}</strong><small>{file.path} · {matchedBy}</small>{snippet&&<em>{snippet}</em>}</span><ChevronRight size={17}/>
                    </button>)}
                    {!results.length&&<div className="empty"><Search size={24}/>找不到符合的內容</div>}
                  </div>
                ) : currentFile ? (
                  fileLoading ? <div className="empty"><LoaderCircle className="spin" size={24}/>正在讀取檔案內容……</div> :
                  fileText.startsWith('無法預覽這個檔案') ? <div className="empty error"><AlertTriangle size={24}/>{fileText}<button className="small-button" onClick={()=>openFile(currentFile)}>重新讀取</button></div> :
                  isMarkdown ? <article className="markdown-view" dangerouslySetInnerHTML={{__html:markdownHtml}}/> :
                  <div className="code-view">
                    <div className="code-toolbar"><div className="window-dots"><i/><i/><i/></div><span>{languageFor(currentFile).toUpperCase()}</span></div>
                    <div className="code-scroll"><pre><code className="hljs" dangerouslySetInnerHTML={{__html:htmlContent}}/></pre></div>
                    <div className="code-footer"><span>{fileText.split('\n').length} 行 · {sizeLabel(new Blob([fileText]).size)}</span><button onClick={()=>copyText(fileText)}><Copy size={13}/> 複製程式碼</button></div>
                  </div>
                ) : folderItems.length ? <div className="file-list">{folderItems.map(renderFolderItem)}</div> :
                  <div className="empty"><Folder size={27}/><strong>這個資料夾是空的</strong><span>目前沒有找到檔案或子資料夾。</span></div>
              }
            </div>
          </section>
        </main>
      </div>





      {introVisible && (
        <div className={`intro-overlay ${introLeaving ? 'is-leaving' : 'is-entering'}`} aria-hidden="true">
          <div className="intro-waves">
            <ShapeWaves
              shapes="mixed"
              cellSize={10}
              dotSize={0.72}
              color="#b8b8b8"
              hoverColor="#ffffff"
              backgroundColor="#050505"
              speed={0.72}
              scale={1.18}
              contrast={1.22}
              brightness={0.62}
              flow={0.1}
              fade={0.18}
              interactive
              splashRadius={76}
              splashStrength={0.8}
              glow={0.24}
              intro
              introDuration={2.8}
              onError={finishIntro}
            />
          </div>
          <div className="intro-copy">
            <span>計算機實務與應用</span>
            <strong>BASH COURSE</strong>
          </div>
        </div>
      )}
      {toast && <div className="toast" role="status">{toast}</div>}
    </div>
  );
}
