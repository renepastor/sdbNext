begin;
/******
* Funciones auxiliares para inserción de datos
*/
CREATE OR REPLACE FUNCTION fsis(_codigo text) RETURNS bigint
AS $$ SELECT id FROM aplication WHERE aplication_cod = $1 LIMIT 1;
$$ LANGUAGE sql;
COMMENT ON FUNCTION fsis IS 'Función para obtener el ID de una aplicación por código';

CREATE OR REPLACE FUNCTION frol(_codigo text, _cod_app text) RETURNS bigint
AS $$ SELECT id FROM roles WHERE rol_cod = $1 AND aplication_id = (SELECT id FROM aplication WHERE aplication_cod = $2) limit 1;
$$LANGUAGE sql;
COMMENT ON FUNCTION frol IS 'Función para obtener el ID de un rol por código y aplicación';

CREATE OR REPLACE FUNCTION fmodulo(_codigo text, _apl text) RETURNS bigint
AS $$ SELECT id FROM module WHERE module_name = $1 AND aplication_id=fsis(_apl) limit 1;
$$LANGUAGE sql;
COMMENT ON FUNCTION fmodulo IS 'Función para obtener el ID de un módulo por nombre y aplicación';

CREATE OR REPLACE FUNCTION frecurso(_titulo text) RETURNS bigint
AS $$ SELECT id FROM resource WHERE title = $1 limit 1;
$$ LANGUAGE sql;
COMMENT ON FUNCTION frecurso IS 'Función para obtener el ID de un recurso por título';

CREATE OR REPLACE FUNCTION fuser(_username text) RETURNS dIdUser
AS $$ SELECT id FROM auth.users WHERE email = $1 limit 1;
$$ LANGUAGE sql;
COMMENT ON FUNCTION fuser IS 'Función para obtener el ID de un usuario por username';

commit;



begin;
-- Habilitar extensión para hashing de contraseñas


-- Aplicacion
INSERT INTO aplication(institucion, aplication_cod, aplication_name, aplication_description, web_url, access_token, asset, created_at, updated_at, updated_by)
VALUES('00', 'RRHH', 'RRHH', 'Talento Humano', '', 'ef8f55fa-8982-43c5-8066-32493d13320c', true, now(), now(), 'admin');

-- rol
INSERT INTO roles (aplication_id, rol_cod, rol_name, asset, created_at, updated_at, updated_by) VALUES (fsis('RRHH'), 'SUPER', 'Superusuario', true, now(), now(), 'admin');
INSERT INTO roles (aplication_id, rol_cod, rol_name, asset, created_at, updated_at, updated_by) VALUES (fsis('RRHH'), 'ADMIN', 'Administrador', true, now(), now(), 'admin');
INSERT INTO roles (aplication_id, rol_cod, rol_name, asset, created_at, updated_at, updated_by) VALUES (fsis('RRHH'), 'RESP-VAC', 'Responsable Vacaciones', true, now(), now(), 'admin');

-- MODULOS
INSERT INTO module (aplication_id, in_order, module_name, icon, asset, created_at, updated_at, updated_by) VALUES (fsis('RRHH'), 1, 'Administración', 'Book', true, now(), now(), 'admin');
INSERT INTO module (aplication_id, in_order, module_name, icon, asset, created_at, updated_at, updated_by) VALUES (fsis('RRHH'), 2, 'Configuración', 'SlidersVertical', true, now(), now(), 'admin');
INSERT INTO module (aplication_id, in_order, module_name, icon, asset, created_at, updated_at, updated_by) VALUES (fsis('RRHH'), 3, 'Reportes', 'Folders', true, now(), now(), 'admin');

-- RECURSOS
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Configuración','RRHH'), 1, 'Organigrama', 'organigrama', true, 'Network', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Configuración','RRHH'), 5, 'Almacenes', 'recinto', true, 'Asterisk', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Configuración','RRHH'), 7, 'Empresa Trasportadora', 'Dot', true, 'opcion-menu', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Configuración','RRHH'), 7, 'Materiales', 'materiales', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Configuración','RRHH'), 3, 'Sub Brupo de Material', 'materialSubGrupo', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Configuración','RRHH'), 2, 'Grupo de Material', 'materialGrupo', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Configuración','RRHH'), 4, 'Unidad Medida', 'unidadMedida', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Configuración','RRHH'), 6, 'Parametros', 'parametro', true, 'Check', true, now(), now(), 'admin');

INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','RRHH'), 1, 'Personas', 'personas', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','RRHH'), 2, 'Funcionarios', 'funcionarios', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','RRHH'), 3, 'Cas', 'cas', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','RRHH'), 4, 'Vacaciones', 'vacacion', true, 'Check', true, now(), now(), 'admin');

INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Reportes','RRHH'), 1, 'Rep. Vacaciones', 'existencia', true, 'Check', true, now(), now(), 'admin');

-- PERMISO
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'RRHH'), frecurso('Organigrama'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'RRHH'), frecurso('Personas'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'RRHH'), frecurso('Funcionarios'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'RRHH'), frecurso('Cas'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'RRHH'), frecurso('Vacaciones'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'RRHH'), frecurso('Rep. Vacaciones'), true, true, true, true, true, now(), now(), 'admin');

-- USUARIO
/*
insert into users(username, password, alias, email, asset, created_at, updated_at, updated_by) 
values ('abel',crypt('L23456*', gen_salt('bf')),'Abel Adalid', 'abeladil@gmail.com', true, now(), now(), 'superadmin');
insert into users(username, password, alias, email, asset, created_at, updated_at, updated_by) 
values ('helen',crypt('L23456*', gen_salt('bf')),'Helen Karan Narvaez', 'helen@gmail.com', true, now(), now(), 'superadmin');
insert into users(username, password, alias, email, asset, created_at, updated_at, updated_by) 
values ('brayan',crypt('L23456*', gen_salt('bf')),'Brayan Araujo', 'brayan@gmail.com', true, now(), now(), 'superadmin');
insert into users(username, password, alias, email, asset, created_at, updated_at, updated_by)
values ('rpmamani',crypt('L23456*', gen_salt('bf')),'Rene Pastor Mamani Flores', 'rpmamani@gmail.com', true, now(), now(), 'superadmin');
insert into users(username, password, alias, email, asset, created_at, updated_at, updated_by) 
values ('jtorrez',crypt('L23456*', gen_salt('bf')),'Josue Torres', 'jtorrez@gmail.com', true, now(), now(), 'superadmin');
*/
-- usuarios rol
INSERT INTO user_roles(rol_id, user_id, asset, created_at, updated_at, updated_by) VALUES(frol('SUPER', 'RRHH'), fuser('adm@correo.com'), true, now(), now(), 'admin');
INSERT INTO user_roles(rol_id, user_id, asset, created_at, updated_at, updated_by) VALUES(frol('ADMIN', 'RRHH'), fuser('adm@correo.com'), true, now(), now(), 'admin');
INSERT INTO user_roles(rol_id, user_id, asset, created_at, updated_at, updated_by) VALUES(frol('RESP-VAC', 'RRHH'), fuser('adm@correo.com'), true, now(), now(), 'admin');

commit;





begin; --******---FILE------
-- Aplicacion
INSERT INTO aplication (institucion, aplication_cod, aplication_name, aplication_description, web_url, access_token, asset, created_at, updated_at, updated_by)
VALUES('10', 'FILES', 'FILES', 'ADMINISTRACION DE ARCHIVOS','', 'ef8f55fa-8982-43c5-8066-32493d13320c', true, now(), now(), 'admin');

-- rol
INSERT INTO roles (aplication_id, rol_cod, rol_name, asset, created_at, updated_at, updated_by) VALUES (fsis('FILES'), 'SUPER', 'Superusuario', true, now(), now(), 'admin');
INSERT INTO roles (aplication_id, rol_cod, rol_name, asset, created_at, updated_at, updated_by) VALUES (fsis('FILES'), 'ADMIN', 'Administrador', true, now(), now(), 'admin');
INSERT INTO roles (aplication_id, rol_cod, rol_name, asset, created_at, updated_at, updated_by) VALUES (fsis('FILES'), 'VAL-DOC', 'Validar Documentos', true, now(), now(), 'admin');
INSERT INTO roles (aplication_id, rol_cod, rol_name, asset, created_at, updated_at, updated_by) VALUES (fsis('FILES'), 'GEN-CONT', 'Generar Contrato', true, now(), now(), 'admin');
INSERT INTO roles (aplication_id, rol_cod, rol_name, asset, created_at, updated_at, updated_by) VALUES (fsis('FILES'), 'SOL-SER', 'Solicitante de Servicios', true, now(), now(), 'admin');

-- MODULOS
INSERT INTO module (aplication_id, in_order, module_name, icon, asset, created_at, updated_at, updated_by) VALUES (fsis('FILES'), 1, 'Administración', 'Book', true, now(), now(), 'admin');
INSERT INTO module (aplication_id, in_order, module_name, icon, asset, created_at, updated_at, updated_by) VALUES (fsis('FILES'), 2, 'Configuración', 'SlidersVertical', true, now(), now(), 'admin');
INSERT INTO module (aplication_id, in_order, module_name, icon, asset, created_at, updated_at, updated_by) VALUES (fsis('FILES'), 3, 'Reportes', 'Folders', true, now(), now(), 'admin');
INSERT INTO module (aplication_id, in_order, module_name, icon, asset, created_at, updated_at, updated_by) VALUES (fsis('FILES'), 4, 'Perfil', 'Contact', true, now(), now(), 'admin');

-- RECURSOS
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','FILES'), 1, 'Admin. Usuarios', 'adminUsuarios', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','FILES'), 1, 'Admin. Entidades', 'adminEntidades', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','FILES'), 1, 'Admin. POA', 'adminPoaForm', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','FILES'), 1, 'Admin. Partidas', 'adminPartidas', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','FILES'), 1, 'Admin. Mis Partidas', 'adminMisPartidas', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','FILES'), 1, 'Admin. Asientos', 'adminContaForm', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','FILES'), 1, 'Admin. Personas', 'adminPersonas', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','FILES'), 1, 'Admin. Asignacion', 'adminAsignacion', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','FILES'), 1, 'Mis Pendientes', 'misPendientes', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','FILES'), 2, 'Generar Contrato', 'admin/generarContrato', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','FILES'), 3, 'Solicitudes', 'admin/solicitudes', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','FILES'), 4, 'Perfil de Usuario', 'adminPerfil', true, 'Check', true, now(), now(), 'admin');

INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Reportes','FILES'), 1, 'Documentos', 'documentos', true, 'Check', true, now(), now(), 'admin');

-- permisos
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'FILES'), frecurso('Admin. Usuarios'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'FILES'), frecurso('Admin. Entidades'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'FILES'), frecurso('Admin. POA'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'FILES'), frecurso('Admin. Partidas'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'FILES'), frecurso('Admin. Mis Partidas'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'FILES'), frecurso('Admin. Asientos'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'FILES'), frecurso('Admin. Personas'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'FILES'), frecurso('Mis Pendientes'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'FILES'), frecurso('Admin. Asignacion'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'FILES'), frecurso('Documentos'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'FILES'), frecurso('Perfil de Usuario'), true, true, true, true, true, now(), now(), 'admin');

INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('VAL-DOC', 'FILES'), frecurso('Admin. Usuarios'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('VAL-DOC', 'FILES'), frecurso('Admin. Personas'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('VAL-DOC', 'FILES'), frecurso('Admin. Asignacion'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('VAL-DOC', 'FILES'), frecurso('Perfil de Usuario'), true, true, true, true, true, now(), now(), 'admin');

INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('GEN-CONT', 'FILES'), frecurso('Generar Contrato'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('GEN-CONT', 'FILES'), frecurso('Mis Pendientes'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('GEN-CONT', 'FILES'), frecurso('Documentos'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('GEN-CONT', 'FILES'), frecurso('Perfil de Usuario'), true, true, true, true, true, now(), now(), 'admin');

INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SOL-SER', 'FILES'), frecurso('Solicitudes'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SOL-SER', 'FILES'), frecurso('Perfil de Usuario'), true, true, true, true, true, now(), now(), 'admin');

-- usuarios rol
INSERT INTO user_roles(rol_id, user_id, asset, created_at, updated_at, updated_by) VALUES(frol('SUPER', 'FILES'), fuser('adm@correo.com'), true, now(), now(), 'admin');


commit;



begin; --******---GANADERIA------
-- Aplicacion
INSERT INTO aplication (institucion, aplication_cod, aplication_name, aplication_description, web_url, access_token, asset, created_at, updated_at, updated_by)
VALUES('10', 'GANADERIA', 'GANADERIA', 'ADMINISTRACION DE GANADERIA','', 'ef8f55fa-8982-43c5-8066-32493d13320c', true, now(), now(), 'admin');

-- rol
INSERT INTO roles (aplication_id, rol_cod, rol_name, asset, created_at, updated_at, updated_by) VALUES (fsis('GANADERIA'), 'SUPER', 'Superusuario', true, now(), now(), 'admin');
INSERT INTO roles (aplication_id, rol_cod, rol_name, asset, created_at, updated_at, updated_by) VALUES (fsis('GANADERIA'), 'ADMIN', 'Administrador', true, now(), now(), 'admin');
INSERT INTO roles (aplication_id, rol_cod, rol_name, asset, created_at, updated_at, updated_by) VALUES (fsis('GANADERIA'), 'CLI-GAN', 'Cliente Ganadero', true, now(), now(), 'admin');

-- MODULOS
INSERT INTO module (aplication_id, in_order, module_name, icon, asset, created_at, updated_at, updated_by) VALUES (fsis('GANADERIA'), 1, 'Administración', 'Book', true, now(), now(), 'admin');
INSERT INTO module (aplication_id, in_order, module_name, icon, asset, created_at, updated_at, updated_by) VALUES (fsis('GANADERIA'), 2, 'Configuración', 'SlidersVertical', true, now(), now(), 'admin');
INSERT INTO module (aplication_id, in_order, module_name, icon, asset, created_at, updated_at, updated_by) VALUES (fsis('GANADERIA'), 3, 'Reportes', 'Folders', true, now(), now(), 'admin');
INSERT INTO module (aplication_id, in_order, module_name, icon, asset, created_at, updated_at, updated_by) VALUES (fsis('GANADERIA'), 4, 'Perfil', 'Contact', true, now(), now(), 'admin');

-- RECURSOS
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','GANADERIA'), 1, 'Admin. Usuarios', 'adminUsuarios', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Administración','GANADERIA'), 1, 'Admin. Entidades', 'adminEntidades', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Configuración','GANADERIA'), 1, 'Conf. uno..', 'conf1', true, 'Check', true, now(), now(), 'admin');
INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Configuración','GANADERIA'), 1, 'Conf. dos..', 'conf2', true, 'Check', true, now(), now(), 'admin');

INSERT INTO resource (module_id, in_order, title, uri, is_menu, icono, asset, created_at, updated_at, updated_by) VALUES (fmodulo('Reportes','GANADERIA'), 1, 'Proyección Confinamiento', 'proyConfinamiento', true, 'Check', true, now(), now(), 'admin');

-- permisos
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'GANADERIA'), frecurso('Admin. Usuarios'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'GANADERIA'), frecurso('Admin. Entidades'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'GANADERIA'), frecurso('Conf. uno..'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'GANADERIA'), frecurso('Conf. dos..'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SUPER', 'GANADERIA'), frecurso('Proyección Confinamiento'), true, true, true, true, true, now(), now(), 'admin');

INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('ADMIN', 'GANADERIA'), frecurso('Admin. Usuarios'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('ADMIN', 'GANADERIA'), frecurso('Admin. Entidades'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('ADMIN', 'GANADERIA'), frecurso('Conf. uno..'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('ADMIN', 'GANADERIA'), frecurso('Conf. dos..'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('ADMIN', 'GANADERIA'), frecurso('Proyección Confinamiento'), true, true, true, true, true, now(), now(), 'admin');

INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('CLI-GAN', 'GANADERIA'), frecurso('Admin. Entidades'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('CLI-GAN', 'GANADERIA'), frecurso('Conf. uno..'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('CLI-GAN', 'GANADERIA'), frecurso('Proyección Confinamiento'), true, true, true, true, true, now(), now(), 'admin');


INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SOL-SER', 'GANADERIA'), frecurso('Solicitudes'), true, true, true, true, true, now(), now(), 'admin');
INSERT INTO rol_resource (rol_id, resource_id, can_read, can_create, can_edit, can_delete, asset, created_at, updated_at, updated_by) VALUES (frol('SOL-SER', 'GANADERIA'), frecurso('Perfil de Usuario'), true, true, true, true, true, now(), now(), 'admin');

-- usuarios rol
INSERT INTO user_roles(rol_id, user_id, asset, created_at, updated_at, updated_by) VALUES(frol('SUPER', 'GANADERIA'), fuser('adm@correo.com'), true, now(), now(), 'admin');


commit;

