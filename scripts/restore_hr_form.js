const fs = require('fs');
const path = require('path');

const transcript = path.join(
  process.env.USERPROFILE,
  '.cursor/projects/e-dello/agent-transcripts/317087e2-1b30-48d4-914f-b7053bb5b5b1/317087e2-1b30-48d4-914f-b7053bb5b5b1.jsonl',
);
const current = path.join('e:/dello/school_erp_app/lib/src/features/hr/presentation/hr_employee_form_page.dart');
const out = current;

const currentText = fs.readFileSync(current, 'utf8');
const marker = 'class HrEmployeeFormPage';
const headEnd = currentText.indexOf(marker);
if (headEnd < 0) {
  console.error('Marker not found');
  process.exit(1);
}
const head = currentText.slice(0, headEnd);

const lines = fs.readFileSync(transcript, 'utf8').split('\n');
for (const line of lines) {
  if (!line.includes('TabController') || !line.includes('hr_employee_form_page')) continue;
  const obj = JSON.parse(line);
  for (const b of obj.message.content) {
    if (b.type !== 'tool_use' || b.name !== 'Write') continue;
    if (!b.input.path.includes('hr_employee_form')) continue;
    let form = b.input.contents;
    const formStart = form.indexOf('import ');
    if (formStart > 0) form = form.slice(formStart);
    form = form.replace(
      "        final next = await repo.nextEmployeeNumber();\n        _employeeNumber.text = next['employeeNumber'] as String? ?? '';",
      '        _employeeNumber.text = await repo.nextEmployeeNumber();',
    );
    form = form.replace(
      '        context.pop();',
      "        context.go(widget.isEdit ? '/hr/employees/${widget.employeeId}' : '/hr/employees');",
    );
    fs.writeFileSync(out, head + form);
    console.log('Restored tabbed form to', out);
    process.exit(0);
  }
}

process.exit(1);
