"""HTTP-адаптер для локального PostgreSQL. Запускать из каталога проекта."""
import json, os, re, subprocess
from pathlib import Path
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
class Handler(SimpleHTTPRequestHandler):
    def do_GET(self):
        if self.path=='/mode.json':
            return self.reply(200,{'mode':'server'})
        super().do_GET()
    def reply(self,status,data):
        body=json.dumps(data,ensure_ascii=False).encode()
        self.send_response(status);self.send_header('Content-Type','application/json; charset=utf-8');self.send_header('Content-Length',str(len(body)));self.end_headers();self.wfile.write(body)
    def do_POST(self):
        path=re.fullmatch(r'/rpc/([a-z]+)',self.path)
        if not path or not (file:=Path('actions',path[1]+'.sql')).is_file():return self.reply(404,{'error':'Команда отсутствует'})
        try:
            if self.headers.get_content_type()!='application/json':raise ValueError('Ожидается JSON')
            n=int(self.headers.get('Content-Length',0))
            if not 0<n<=8192:raise ValueError('Размер запроса вне допуска')
            payload=json.loads(self.rfile.read(n))
            if not isinstance(payload,dict):raise ValueError('Нужен объект')
            sql='PREPARE operation(jsonb) AS '+file.read_text().strip().rstrip(';')+";\nEXECUTE operation(:'body'::jsonb);"
            r=subprocess.run(['psql','-XAtq','-v','ON_ERROR_STOP=1','-v','body='+json.dumps(payload)],input=sql,text=True,capture_output=True,timeout=12)
            if r.returncode:return self.reply(400,{'error':'Проверь данные и ограничения операции.'})
            self.reply(200,{'value':json.loads(r.stdout.strip() or 'null')})
        except (ValueError,subprocess.TimeoutExpired) as e:self.reply(400,{'error':str(e)})
if __name__=='__main__':ThreadingHTTPServer(('0.0.0.0',int(os.getenv('PORT','8080'))),Handler).serve_forever()
