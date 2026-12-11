## 변경 요약 (Summary)
- 대상 법령 / 모듈:
- 변경 유형: [ ] 신규 법령 이식 (Plane 1) / [ ] 기존 법령 개정 반영 / [ ] 코어 엔진·하네스 개선 / [ ] Plane 2 해석 플러그인

## 필수 검증 체크리스트 (Agent & Human Mandatory)
- [ ] **Plane 1 순수성:** `src/laws/**`에 대법원 판례·학설 기준이 혼입되지 않았으며, 불확정 개념은 빈 `StatutorySlot`으로 분리됨
- [ ] **한국 법령 위계 정합성:** 폴더 위계(`constitution/` · `statutes/` · `decrees/` · `ministerial_rules/`)와 `rank` 및 `delegatedFrom`이 일치함
- [ ] **원문 해시 잠금:** `npm run port-law -- --lock-all` 실행 및 Lean 해시 바인딩 동기화 완료
- [ ] **아키텍처 적합성 테스트:** `npm run test:arch` 통과
- [ ] **전체 테스트 & 하네스:** `npm test` 및 `npm run harness` 통과
- [ ] **원문 역번역 대조 검수:** `reports/<lawSlug>/backtranslation_audit.md`의 원문 ↔ IR 역번역 일치 확인 완료
