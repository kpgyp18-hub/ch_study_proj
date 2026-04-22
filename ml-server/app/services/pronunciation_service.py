import io
import tempfile
import os
from difflib import SequenceMatcher
from functools import lru_cache

import av
import librosa
import numpy as np
from gtts import gTTS

_N_MFCC = 13
_TARGET_SR = 16000
_ACOUSTIC_WEIGHT = 0.6
_TEXT_WEIGHT = 0.4

_FEEDBACK_TABLE = [
    (90, '완벽해요! 원어민 수준입니다.'),
    (75, '아주 좋아요! 발음이 정확합니다.'),
    (60, '괜찮아요. 조금 더 연습해보세요.'),
    (40, '발음을 더 명확하게 해보세요.'),
    (0,  '기준 발음을 듣고 따라해보세요.'),
]


def _load_audio_av(data: bytes) -> tuple[np.ndarray, int]:
    """PyAV로 WebM/Opus/WAV 등 모든 포맷 로드 — 시스템 ffmpeg 불필요."""
    frames: list[np.ndarray] = []
    sample_rate = _TARGET_SR

    with av.open(io.BytesIO(data)) as container:
        stream = container.streams.audio[0]
        sample_rate = stream.sample_rate or _TARGET_SR
        for frame in container.decode(stream):
            arr = frame.to_ndarray()          # (channels, samples) int16/float
            if arr.dtype != np.float32:
                arr = arr.astype(np.float32) / np.iinfo(np.int16).max
            if arr.ndim > 1:
                arr = arr.mean(axis=0)        # stereo → mono
            frames.append(arr)

    if not frames:
        return np.zeros(_TARGET_SR, dtype=np.float32), _TARGET_SR

    audio = np.concatenate(frames)
    return audio, sample_rate


@lru_cache(maxsize=256)
def _reference_mfcc(hanzi: str) -> np.ndarray:
    """gTTS로 기준 발음 생성 후 MFCC 추출 (캐시됨)."""
    tts = gTTS(text=hanzi, lang='zh-cn', slow=False)
    with tempfile.NamedTemporaryFile(suffix='.mp3', delete=False) as f:
        tts.save(f.name)
        tmp_path = f.name

    try:
        y, sr = librosa.load(tmp_path, sr=_TARGET_SR, mono=True)
    finally:
        os.unlink(tmp_path)

    return _extract_mfcc(y)


def _extract_mfcc(y: np.ndarray) -> np.ndarray:
    mfcc = librosa.feature.mfcc(y=y, sr=_TARGET_SR, n_mfcc=_N_MFCC)
    # delta 추가로 시간 변화 특성 반영
    delta = librosa.feature.delta(mfcc)
    features = np.vstack([mfcc, delta])  # (2*N_MFCC, T)
    return features


def _dtw_score(feat_user: np.ndarray, feat_ref: np.ndarray) -> float:
    """librosa DTW로 거리 계산 → 0~100 점수 변환."""
    D, _ = librosa.sequence.dtw(feat_user, feat_ref, metric='cosine')
    # 경로 길이로 정규화
    path_len = max(feat_user.shape[1], feat_ref.shape[1])
    dist = float(D[-1, -1]) / max(path_len, 1)
    # cosine 거리는 0~2 범위 → 점수 변환
    score = max(0.0, min(100.0, (1.0 - dist / 2.0) * 100.0))
    return round(score, 1)


def _text_score(recognized: str, expected: str) -> float:
    if not recognized:
        return 0.0
    ratio = SequenceMatcher(None, recognized.strip(), expected.strip()).ratio()
    return round(ratio * 100, 1)


def _feedback(score: float) -> str:
    return next(msg for threshold, msg in _FEEDBACK_TABLE if score >= threshold)


def analyze(
    audio_bytes: bytes,
    hanzi: str,
    recognized_text: str,
) -> dict:
    # 1) 사용자 오디오 로드
    y_user, sr_user = _load_audio_av(audio_bytes)
    if sr_user != _TARGET_SR:
        y_user = librosa.resample(y_user, orig_sr=sr_user, target_sr=_TARGET_SR)

    # 2) MFCC 추출
    feat_user = _extract_mfcc(y_user)

    # 3) 기준 발음 MFCC (캐시)
    feat_ref = _reference_mfcc(hanzi)

    # 4) 채점
    acoustic = _dtw_score(feat_user, feat_ref)
    text = _text_score(recognized_text, hanzi)
    combined = round(acoustic * _ACOUSTIC_WEIGHT + text * _TEXT_WEIGHT, 1)

    return {
        'acoustic_score': acoustic,
        'text_score': text,
        'combined_score': combined,
        'feedback': _feedback(combined),
        'recognized_text': recognized_text,
        'expected_text': hanzi,
    }
