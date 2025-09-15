import { useState, useRef, useEffect } from 'react'
import './App.css'

// API Base URL - Docker環境対応
const API_BASE_URL = typeof __API_BASE_URL__ !== 'undefined' ? __API_BASE_URL__ : 'http://localhost:8000'

interface CloneResponse {
  message: string
  file_id: string
  text: string
  language: string
  status: string
  download_url: string
}

function App() {
  const [text, setText] = useState('')
  const [language, setLanguage] = useState('en')
  const [audioFile, setAudioFile] = useState<File | null>(null)
  const [isLoading, setIsLoading] = useState(false)
  const [result, setResult] = useState<CloneResponse | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [audioUrl, setAudioUrl] = useState<string | null>(null)
  const [backendStatus, setBackendStatus] = useState<{
    available: boolean,
    ttsLoaded: boolean,
    error?: string
  }>({ available: false, ttsLoaded: false })
  const fileInputRef = useRef<HTMLInputElement>(null)
  const audioRef = useRef<HTMLAudioElement>(null)

  // バックエンドの健康状態をチェック
  useEffect(() => {
    const checkBackendStatus = async () => {
      try {
        const response = await fetch(`${API_BASE_URL}/health`)
        if (response.ok) {
          const data = await response.json()
          setBackendStatus({
            available: true,
            ttsLoaded: data.tts_loaded,
            error: data.tts_error
          })
        } else {
          setBackendStatus({
            available: false,
            ttsLoaded: false,
            error: 'Backend connection failed'
          })
        }
      } catch (err) {
        setBackendStatus({
          available: false,
          ttsLoaded: false,
          error: 'Cannot connect to backend'
        })
      }
    }

    checkBackendStatus()
  }, [])

  const handleFileChange = (event: React.ChangeEvent<HTMLInputElement>) => {
    const file = event.target.files?.[0]
    if (file) {
      // 音声ファイルの検証
      if (!file.type.startsWith('audio/')) {
        setError('音声ファイルを選択してください')
        return
      }
      setAudioFile(file)
      setError(null)
    }
  }

  const handleSubmit = async (event: React.FormEvent) => {
    event.preventDefault()

    if (!text.trim()) {
      setError('テキストを入力してください')
      return
    }

    if (!audioFile) {
      setError('音声ファイルを選択してください')
      return
    }

    setIsLoading(true)
    setError(null)
    setResult(null)

    try {
      const formData = new FormData()
      formData.append('text', text)
      formData.append('speaker_wav', audioFile)
      formData.append('language', language)

      const response = await fetch(`${API_BASE_URL}/clone-voice`, {
        method: 'POST',
        body: formData,
      })

      if (!response.ok) {
        const errorData = await response.json().catch(() => ({}))
        const errorMessage = errorData.detail || `HTTP ${response.status}: ${response.statusText}`

        // TTS関連のエラーかチェック
        if (response.status === 503 || (errorData.detail && errorData.detail.includes('TTS'))) {
          throw new Error(`音声合成サービスエラー: ${errorMessage}\n\n💡 解決方法:\n1. バックエンドコンソールでエラー詳細を確認\n2. 修正スクリプトを実行: ./fix_coqpit.sh\n3. 仮想環境セットアップ: ./setup_venv.sh`)
        }

        throw new Error(errorMessage)
      }

      const data: CloneResponse = await response.json()
      setResult(data)

      // 音声ファイルのURLを生成
      const audioUrl = `${API_BASE_URL}${data.download_url}`
      setAudioUrl(audioUrl)
    } catch (err) {
      setError(err instanceof Error ? err.message : 'エラーが発生しました')
    } finally {
      setIsLoading(false)
    }
  }

  const handleDownload = () => {
    if (result) {
      const downloadUrl = `${API_BASE_URL}${result.download_url}`
      window.open(downloadUrl, '_blank')
    }
  }

  const resetForm = () => {
    setText('')
    setAudioFile(null)
    setResult(null)
    setError(null)
    setAudioUrl(null)
    if (fileInputRef.current) {
      fileInputRef.current.value = ''
    }
    if (audioRef.current) {
      audioRef.current.pause()
      audioRef.current.currentTime = 0
    }
  }

  const playAudio = () => {
    if (audioRef.current) {
      audioRef.current.play().catch(console.error)
    }
  }

  const pauseAudio = () => {
    if (audioRef.current) {
      audioRef.current.pause()
    }
  }

  return (
    <div className="app">
      <header className="app-header">
        <h1>🎙️ Voice Clone Service</h1>
        <p>AIを使って音声をクローンします</p>

        {/* バックエンド状態表示 */}
        <div className="status-indicator">
          {backendStatus.available ? (
            backendStatus.ttsLoaded ? (
              <span className="status-good">🟢 Ready</span>
            ) : (
              <span className="status-warning">
                🟡 Backend connected, TTS unavailable
                {backendStatus.error && (
                  <div className="status-error-detail">
                    {backendStatus.error}
                  </div>
                )}
              </span>
            )
          ) : (
            <span className="status-error">🔴 Backend disconnected</span>
          )}
        </div>
      </header>

      <main className="main-content">
        <form onSubmit={handleSubmit} className="clone-form">
          <div className="form-group">
            <label htmlFor="text">合成したいテキスト:</label>
            <textarea
              id="text"
              value={text}
              onChange={(e) => setText(e.target.value)}
              placeholder="ここに合成したいテキストを入力してください..."
              rows={4}
              required
            />
          </div>

          <div className="form-group">
            <label htmlFor="language">言語:</label>
            <select
              id="language"
              value={language}
              onChange={(e) => setLanguage(e.target.value)}
            >
              <option value="en">英語</option>
              <option value="ja">日本語</option>
              <option value="es">スペイン語</option>
              <option value="fr">フランス語</option>
              <option value="de">ドイツ語</option>
              <option value="it">イタリア語</option>
              <option value="pt">ポルトガル語</option>
              <option value="ru">ロシア語</option>
              <option value="ko">韓国語</option>
              <option value="zh">中国語</option>
            </select>
          </div>

          <div className="form-group">
            <label htmlFor="audio">参照音声ファイル (WAV形式推奨):</label>
            <input
              id="audio"
              type="file"
              accept="audio/*"
              onChange={handleFileChange}
              ref={fileInputRef}
              required
            />
            {audioFile && (
              <p className="file-info">
                選択されたファイル: {audioFile.name}
              </p>
            )}
          </div>

          {error && (
            <div className="error-message">
              ❌ {error}
            </div>
          )}

          <div className="form-actions">
            <button
              type="submit"
              disabled={isLoading || !backendStatus.ttsLoaded}
              className="submit-button"
            >
              {isLoading
                ? '処理中...'
                : !backendStatus.ttsLoaded
                  ? 'TTS準備中...'
                  : '🎵 音声を生成'}
            </button>

            <button
              type="button"
              onClick={resetForm}
              className="reset-button"
            >
              🔄 リセット
            </button>
          </div>
        </form>

        {result && (
          <div className="result-section">
            <h2>✅ 生成完了!</h2>
            <div className="result-info">
              <p><strong>テキスト:</strong> {result.text}</p>
              <p><strong>言語:</strong> {result.language}</p>
              <p><strong>ステータス:</strong> {result.status}</p>
            </div>

            {audioUrl && (
              <div className="audio-player">
                <audio
                  ref={audioRef}
                  src={audioUrl}
                  controls
                  className="audio-element"
                >
                  お使いのブラウザは音声再生をサポートしていません。
                </audio>
              </div>
            )}

            <div className="download-section">
              <div className="action-buttons">
                <button onClick={playAudio} className="play-button">
                  ▶️ 再生
                </button>
                <button onClick={pauseAudio} className="pause-button">
                  ⏸️ 一時停止
                </button>
                <button onClick={handleDownload} className="download-button">
                  💾 ダウンロード
                </button>
              </div>
            </div>
          </div>
        )}
      </main>
    </div>
  )
}

export default App
