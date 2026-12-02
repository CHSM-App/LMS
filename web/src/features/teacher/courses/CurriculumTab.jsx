import { useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useTranslation } from 'react-i18next';
import { api } from '../../../api/client';
import { Button, Card, Checkbox, EmptyState, Input, Modal, Select, Spinner, Textarea, useToast, FileUpload, LiveStageBadge } from '../../../components';
import { uploadSmall } from '../../../utils/upload';
import { VideoSourceField } from './VideoSourceField';
import { LiveLessonFields, emptyLive, liveBody } from './LiveLessonFields';
import { RecordingModal } from './RecordingModal';
import { LiveSessionDialog } from './LiveSessionDialog';
import { formatDateTime } from '../../../utils/format';

// The batch sessions of a live lesson (older API answers carry only the lesson's own session).
const sessionsOf = (c) => c.live.sessions
  ?? (c.live.liveClassId ? [{ contentId: c.id, ...c.live, recording: c.recording }] : []);

const swap = (list, i, j) => {
  const next = list.map((x) => x.id);
  [next[i], next[j]] = [next[j], next[i]];
  return next;
};

function MoveButtons({ name, index, count, onMove }) {
  const { t } = useTranslation();
  return (
    <span className="row" style={{ gap: 2 }}>
      <button type="button" className="icon-btn" disabled={index === 0} aria-label={t('curriculum.moveUp', { name })} onClick={() => onMove(index, index - 1)}>↑</button>
      <button type="button" className="icon-btn" disabled={index === count - 1} aria-label={t('curriculum.moveDown', { name })} onClick={() => onMove(index, index + 1)}>↓</button>
    </span>
  );
}

function NameDialog({ title, initial = '', withDescription, onSave, onClose, saving, error }) {
  const { t } = useTranslation();
  const [name, setName] = useState(initial.name || '');
  const [description, setDescription] = useState(initial.description || '');
  const [local, setLocal] = useState('');
  const submit = () => {
    if (!name.trim()) return setLocal(t('validation.required'));
    return onSave({ name: name.trim(), description: description.trim() || null });
  };
  return (
    <Modal open title={title} onClose={onClose} footer={<><Button variant="secondary" onClick={onClose}>{t('common.cancel')}</Button><Button loading={saving} onClick={submit}>{t('common.save')}</Button></>}>
      <Input label={t('common.name')} value={name} onChange={(e) => setName(e.target.value)} error={local || error} required autoFocus />
      {withDescription && <Textarea label={`${t('curriculum.description')} (${t('common.optional')})`} value={description} onChange={(e) => setDescription(e.target.value)} />}
    </Modal>
  );
}

function ContentDialog({ courseId, initial, onSave, onClose, saving, error }) {
  const { t } = useTranslation();
  const [live, setLive] = useState(() => emptyLive(initial));
  const isTemplate = initial?.type === 'live' && !initial.live?.liveClassId;
  const [f, setF] = useState(() => ({
    title: initial?.title || '',
    type: initial?.type || 'video',
    video: initial?.type === 'video' ? (initial.videoSource === 'upload' ? { source: 'upload', fileKey: initial.fileKey, url: initial.url } : { source: initial.videoSource, url: initial.url }) : null,
    url: initial?.type === 'link' ? initial.url : '',
    fileKey: initial?.type === 'pdf' ? initial.fileKey : null,
    isFreePreview: !!initial?.isFreePreview,
  }));
  const [local, setLocal] = useState('');
  const [pdfError, setPdfError] = useState('');
  const submit = () => {
    if (!f.title.trim()) return setLocal(t('validation.required'));
    if (f.type === 'live') {
      // A lesson added without a date is only renamed here; its batches are scheduled with "Add batch" or the batch's Live schedule.
      if (isTemplate) return onSave({ title: f.title.trim(), type: 'live' });
      const lb = liveBody(live);
      if (lb.error) return setLocal(t('content.live.needDateForBatch'));
      return onSave({ title: f.title.trim(), type: 'live', ...lb });
    }
    const body = { title: f.title.trim(), type: f.type, isFreePreview: f.isFreePreview };
    if (f.type === 'video') {
      if (!f.video) return setLocal(t('curriculum.needVideo'));
      Object.assign(body, f.video.source === 'upload' ? { videoSource: 'upload', fileKey: f.video.fileKey } : { videoSource: f.video.source, url: f.video.url });
    }
    if (f.type === 'pdf') {
      if (!f.fileKey) return setLocal(t('curriculum.needPdf'));
      body.fileKey = f.fileKey;
    }
    if (f.type === 'link') body.url = f.url;
    return onSave(body);
  };
  const onPdf = async (file) => {
    setPdfError('');
    try {
      setF((x) => ({ ...x, fileKey: null }));
      const r = await uploadSmall('pdf', file);
      setF((x) => ({ ...x, fileKey: r.key }));
    } catch (e) {
      setPdfError(e.message);
    }
  };
  return (
    <Modal open size="lg" title={initial ? t('curriculum.editContent') : t('curriculum.addContent')} onClose={onClose}
      footer={<><Button variant="secondary" onClick={onClose}>{t('common.cancel')}</Button><Button loading={saving} onClick={submit}>{t('common.save')}</Button></>}>
      <Input label={t('curriculum.contentTitle')} value={f.title} onChange={(e) => setF((x) => ({ ...x, title: e.target.value }))} required autoFocus />
      {/* A live lesson stays live (the API refuses switching), so its type is fixed when editing. */}
      <Select label={t('curriculum.type')} value={f.type} onChange={(e) => setF((x) => ({ ...x, type: e.target.value }))}
        disabled={!!initial && initial.type === 'live'}
        options={[
          { value: 'video', label: t('curriculum.types.video') }, { value: 'pdf', label: t('curriculum.types.pdf') },
          { value: 'link', label: t('curriculum.types.link') },
          ...(!initial || initial.type === 'live' ? [{ value: 'live', label: t('curriculum.types.live') }] : []),
        ]} />
      {f.type === 'live' && !isTemplate && <LiveLessonFields courseId={courseId} topic={f.title} value={live} onChange={setLive} />}
      {f.type === 'video' && <VideoSourceField label={t('curriculum.types.video')} kind="video" value={f.video} onChange={(v) => setF((x) => ({ ...x, video: v }))} required />}
      {f.type === 'pdf' && (
        <FileUpload label={t('curriculum.pdfFile')} accept="application/pdf" maxMb={20} onFile={onPdf} error={pdfError} hint={f.fileKey ? t('curriculum.pdfReady') : t('curriculum.pdfHint')} required />
      )}
      {f.type === 'link' && <Input label={t('curriculum.linkUrl')} type="url" value={f.url} onChange={(e) => setF((x) => ({ ...x, url: e.target.value }))} placeholder="https://" required />}
      {f.type !== 'live' && <Checkbox label={t('curriculum.freePreview')} checked={f.isFreePreview} onChange={(e) => setF((x) => ({ ...x, isFreePreview: e.target.checked }))} />}
      {(local || error) && <p className="field__error" role="alert">{local || error}</p>}
    </Modal>
  );
}

export function CurriculumTab({ courseId, courseTitle }) {
  const { t, i18n } = useTranslation();
  const qc = useQueryClient();
  const toast = useToast();
  const [dialog, setDialog] = useState(null);
  const key = ['teacher', 'curriculum', courseId];
  const q = useQuery({ queryKey: key, queryFn: () => api.get(`/teacher/courses/${courseId}/curriculum`) });
  const refresh = () => {
    qc.invalidateQueries({ queryKey: key });
    qc.invalidateQueries({ queryKey: ['teacher', 'course'] });
  };
  const run = useMutation({
    mutationFn: ({ method, path, body }) => api[method](path, body),
    onSuccess: () => {
      setDialog(null);
      refresh();
    },
    onError: (e) => toast.show({ kind: 'error', message: e.message }),
  });
  const save = (method, path) => (body) => run.mutate({ method, path, body });
  // Course > Module > Lesson: the first module quietly creates the one hidden subject (named after the course).
  const firstModule = useMutation({
    mutationFn: async (body) => {
      const sub = await api.post(`/teacher/courses/${courseId}/subjects`, { name: (courseTitle || t('curriculum.defaultSubject')).slice(0, 120) });
      return api.post(`/teacher/subjects/${sub.data.id}/modules`, body);
    },
    onSuccess: () => {
      setDialog(null);
      refresh();
    },
    onError: (e) => toast.show({ kind: 'error', message: e.message }),
  });

  if (q.isLoading) return <Spinner label={t('common.loading')} />;
  if (q.error) return <EmptyState title={q.error.message} action={{ label: t('common.retry'), onClick: q.refetch }} />;
  const { subjects } = q.data.data;
  const simple = subjects.length <= 1; // one subject = hidden: teachers see Module > Lesson only
  const subjectBody = (s) => (
    <>
        {s.description && <p className="muted">{s.description}</p>}
        <ol className="curriculum">
          {s.modules.map((m, mi) => (
            <li key={m.id} className="curriculum__module">
              <div className="row row--between">
                <strong>{m.name}</strong>
                <span className="row">
                  <MoveButtons name={m.name} index={mi} count={s.modules.length} onMove={(i, j) => run.mutate({ method: 'put', path: `/teacher/subjects/${s.id}/modules/order`, body: { moduleIds: swap(s.modules, i, j) } })} />
                  <Button variant="ghost" size="sm" onClick={() => setDialog({ kind: 'module', item: m, subjectId: s.id })}>{t('common.edit')}</Button>
                  <Button variant="ghost" size="sm" onClick={() => run.mutate({ method: 'del', path: `/teacher/modules/${m.id}` })}>{t('common.delete')}</Button>
                </span>
              </div>
              <ul className="curriculum__contents">
                {m.contents.map((c, ci) => (
                  <li key={c.id} className="row row--between">
                    <span>
                      <span className="badge badge--neutral">{t(`curriculum.types.${c.type}`)}</span> {c.title}
                      {c.isFreePreview && <span className="muted"> · {t('curriculum.free')}</span>}
                      {c.live && sessionsOf(c).length === 0 && <>{' '}<LiveStageBadge stage="unscheduled" /></>}
                      {c.live && (
                        <ul className="curriculum__contents">
                          {sessionsOf(c).map((s) => (
                            <li key={s.contentId} className="row row--between">
                              <span>
                                <LiveStageBadge stage={s.stage} />
                                <span className="muted"> {s.batch ? s.batch.name : t('content.live.allBatches')} · {formatDateTime(s.startsAt, i18n.language)}</span>
                              </span>
                              {s.recording
                                ? <Button variant="ghost" size="sm" onClick={() => run.mutate({ method: 'del', path: `/teacher/contents/${s.contentId}/recording` })}>{t('content.live.removeRecording')}</Button>
                                : <Button variant="compact" size="sm" onClick={() => setDialog({ kind: 'recording', item: { ...c, id: s.contentId } })}>{t('content.live.addRecording')}</Button>}
                            </li>
                          ))}
                        </ul>
                      )}
                    </span>
                    <span className="row">
                      {c.live && (
                        <Button variant="compact" size="sm" onClick={() => setDialog({ kind: 'session', item: c })}>{t('content.live.addBatch')}</Button>
                      )}
                      <MoveButtons name={c.title} index={ci} count={m.contents.length} onMove={(i, j) => run.mutate({ method: 'put', path: `/teacher/modules/${m.id}/contents/order`, body: { contentIds: swap(m.contents, i, j) } })} />
                      <Button variant="ghost" size="sm" onClick={() => setDialog({ kind: 'content', item: c, moduleId: m.id })}>{t('common.edit')}</Button>
                      <Button variant="ghost" size="sm" onClick={() => (c.live && sessionsOf(c).length ? setDialog({ kind: 'deleteLive', item: c }) : run.mutate({ method: 'del', path: `/teacher/contents/${c.id}` }))}>{t('common.delete')}</Button>
                    </span>
                  </li>
                ))}
              </ul>
              <Button variant="compact" size="sm" onClick={() => setDialog({ kind: 'content', moduleId: m.id })}>{t('curriculum.addContent')}</Button>
            </li>
          ))}
        </ol>
        <Button variant="compact" size="sm" onClick={() => setDialog({ kind: 'module', subjectId: s.id })}>{t('curriculum.addModule')}</Button>
    </>
  );

  return (
    <div className="stack">
      {!simple && <div className="row"><Button variant="compact" onClick={() => setDialog({ kind: 'subject' })}>{t('curriculum.addSubject')}</Button></div>}
      {subjects.length === 0 && (
        <>
          <div className="row"><Button variant="compact" onClick={() => setDialog({ kind: 'module', subjectId: null })}>{t('curriculum.addModule')}</Button></div>
          <EmptyState title={t('curriculum.empty')} body={t('curriculum.emptyBody')} />
        </>
      )}
      {simple && subjects.length === 1 && <Card title={t('curriculum.modules')}>{subjectBody(subjects[0])}</Card>}
      {!simple && subjects.map((s, si) => (
        <Card
          key={s.id}
          title={s.name}
          actions={
            <>
              <MoveButtons name={s.name} index={si} count={subjects.length} onMove={(i, j) => run.mutate({ method: 'put', path: `/teacher/courses/${courseId}/subjects/order`, body: { subjectIds: swap(subjects, i, j) } })} />
              <Button variant="ghost" size="sm" onClick={() => setDialog({ kind: 'subject', item: s })}>{t('common.edit')}</Button>
              <Button variant="ghost" size="sm" onClick={() => run.mutate({ method: 'del', path: `/teacher/subjects/${s.id}` })}>{t('common.delete')}</Button>
            </>
          }
        >
          {subjectBody(s)}
        </Card>
      ))}

      {dialog?.kind === 'subject' && (
        <NameDialog
          withDescription
          title={dialog.item ? t('curriculum.editSubject') : t('curriculum.addSubject')}
          initial={dialog.item}
          saving={run.isPending}
          onClose={() => setDialog(null)}
          onSave={dialog.item ? save('put', `/teacher/subjects/${dialog.item.id}`) : save('post', `/teacher/courses/${courseId}/subjects`)}
        />
      )}
      {dialog?.kind === 'module' && (
        <NameDialog
          title={dialog.item ? t('curriculum.editModule') : t('curriculum.addModule')}
          initial={dialog.item}
          onClose={() => setDialog(null)}
          saving={run.isPending || firstModule.isPending}
          onSave={dialog.item ? save('put', `/teacher/modules/${dialog.item.id}`) : dialog.subjectId ? save('post', `/teacher/subjects/${dialog.subjectId}/modules`) : (body) => firstModule.mutate(body)}
        />
      )}
      {dialog?.kind === 'content' && (
        <ContentDialog
          courseId={courseId}
          initial={dialog.item}
          saving={run.isPending}
          onClose={() => setDialog(null)}
          onSave={dialog.item ? save('put', `/teacher/contents/${dialog.item.id}`) : save('post', `/teacher/modules/${dialog.moduleId}/contents`)}
        />
      )}
      {dialog?.kind === 'deleteLive' && (
        <Modal open title={t('content.live.deleteTitle', { title: dialog.item.title })} onClose={() => setDialog(null)}
          footer={<><Button variant="secondary" onClick={() => setDialog(null)}>{t('common.cancel')}</Button><Button loading={run.isPending} onClick={() => run.mutate({ method: 'del', path: `/teacher/contents/${dialog.item.id}` })}>{t('common.delete')}</Button></>}>
          <p>{t('content.live.deleteBody', { batches: sessionsOf(dialog.item).map((s) => (s.batch ? s.batch.name : t('content.live.allBatches'))).join(', ') })}</p>
        </Modal>
      )}
      {dialog?.kind === 'session' && (
        <LiveSessionDialog courseId={courseId} lesson={dialog.item} saving={run.isPending} onClose={() => setDialog(null)} onSave={save('post', `/teacher/contents/${dialog.item.id}/sessions`)} />
      )}
      {dialog?.kind === 'recording' && (
        <RecordingModal lesson={dialog.item} saving={run.isPending} onClose={() => setDialog(null)} onSave={save('put', `/teacher/contents/${dialog.item.id}/recording`)} />
      )}
    </div>
  );
}
