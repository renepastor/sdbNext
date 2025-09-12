-- ===========================================
-- DOMINIOS PERSONALIZADOS (ya definidos con comentarios inline)
-- ===========================================
create domain dFKey      as bigint not null; -- Para llaves foráneas obligatorias
create domain dFKeyN     as bigint default null; -- Para llaves foráneas opcionales
create domain dText      as text not null; -- Texto obligatorio
create domain dTextArea  as text not null; -- Área de texto obligatorio
create domain dTextN     as text default ''; -- Texto opcional, valor por defecto cadena vacía
create domain dNumber    as integer not null; -- Números enteros obligatorios
create domain dIs        as boolean default true; -- Valor booleano, por defecto verdadero
create domain dAsset     as boolean default true; -- Para marcar si el registro está activo
create domain dDateTime  as timestamp default now(); -- Fecha y hora, por defecto el momento actual
create domain dDate      as date default now(); -- Solo fecha, por defecto la actual
create domain dTime      as time default '00:00'; -- Solo hora, por defecto 00:00
create domain dUser      as text default ''; -- Usuario que realizó la última actualización
create domain dJson      as json default '{}'; -- Campo JSON por defecto vacío
create domain dDecimal   as numeric(18, 2) default 0.00; -- Decimales, por defecto 0.00
create domain dArray     as json default '[]'; -- Arreglo JSON por defecto vacío
create domain dIdUser    as uuid; -- Para llaves foráneas obligatorias

-- ===========================================
-- ESQUEMA: auth (usuarios y autenticación)
-- ===========================================
begin;

  CREATE TABLE aplication (
    id                     bigserial PRIMARY KEY,
    institucion            dText,
    aplication_cod         dText,
    aplication_name        dText,
    aplication_description dText,
    web_url                dText,
    access_token           dText,
    asset                  dAsset,
    created_at             dDateTime,
    updated_at             dDateTime,
    updated_by             dUser
  );
  COMMENT ON TABLE aplication IS 'Almacenamiento de sistemas para acceder con privilegios en la vista';
  COMMENT ON COLUMN aplication.id IS 'Identificador único de la aplicación';
  COMMENT ON COLUMN aplication.institucion IS 'Código de la institución';
  COMMENT ON COLUMN aplication.aplication_cod IS 'Código único de la aplicación';
  COMMENT ON COLUMN aplication.aplication_name IS 'Nombre de la aplicación';
  COMMENT ON COLUMN aplication.aplication_description IS 'Descripción de la aplicación';
  COMMENT ON COLUMN aplication.web_url IS 'URL de acceso a la aplicación';
  COMMENT ON COLUMN aplication.access_token IS 'Token de acceso para la aplicación';
  COMMENT ON COLUMN aplication.asset IS 'Indica si la aplicación está activa';
  COMMENT ON COLUMN aplication.created_at IS 'Fecha de creación del registro';
  COMMENT ON COLUMN aplication.updated_at IS 'Fecha de última actualización';
  COMMENT ON COLUMN aplication.updated_by IS 'Usuario que realizó la última actualización';

  CREATE TABLE module (
    id              bigserial PRIMARY KEY,
    aplication_id   dFKey,
    in_order        dNumber,
    module_name     dText,
    icon            dText,
    asset           dAsset,
    created_at      dDateTime,
    updated_at      dDateTime,
    updated_by      dUser
  );
  COMMENT ON TABLE module IS 'Módulos de cada aplicación del sistema';
  COMMENT ON COLUMN module.id IS 'Identificador único del módulo';
  COMMENT ON COLUMN module.aplication_id IS 'Identificador de la aplicación a la que pertenece';
  COMMENT ON COLUMN module.in_order IS 'Orden de aparición del módulo';
  COMMENT ON COLUMN module.module_name IS 'Nombre del módulo';
  COMMENT ON COLUMN module.icon IS 'Ícono asociado al módulo';
  COMMENT ON COLUMN module.asset IS 'Indica si el módulo está activo';
  COMMENT ON COLUMN module.created_at IS 'Fecha de creación del registro';
  COMMENT ON COLUMN module.updated_at IS 'Fecha de última actualización';
  COMMENT ON COLUMN module.updated_by IS 'Usuario que realizó la última actualización';

  CREATE TABLE resource (
    id              bigserial PRIMARY KEY,
    module_id       dFKey,
    in_order        dNumber,
    title           dText,
    uri             dText,
    is_menu         dIs,
    icono           dText,
    asset           dAsset,
    created_at      dDateTime,
    updated_at      dDateTime,
    updated_by      dUser
  );
  COMMENT ON TABLE resource IS 'Recursos (páginas/funcionalidades) de cada módulo';
  COMMENT ON COLUMN resource.id IS 'Identificador único del recurso';
  COMMENT ON COLUMN resource.module_id IS 'Identificador del módulo al que pertenece';
  COMMENT ON COLUMN resource.in_order IS 'Orden de aparición del recurso';
  COMMENT ON COLUMN resource.title IS 'Título del recurso';
  COMMENT ON COLUMN resource.uri IS 'URI de acceso al recurso';
  COMMENT ON COLUMN resource.is_menu IS 'Indica si el recurso aparece en el menú';
  COMMENT ON COLUMN resource.icono IS 'Ícono asociado al recurso';
  COMMENT ON COLUMN resource.asset IS 'Indica si el recurso está activo';
  COMMENT ON COLUMN resource.created_at IS 'Fecha de creación del registro';
  COMMENT ON COLUMN resource.updated_at IS 'Fecha de última actualización';
  COMMENT ON COLUMN resource.updated_by IS 'Usuario que realizó la última actualización';

  CREATE TABLE roles (
    id              bigserial PRIMARY KEY,
    aplication_id   dFkey,
    rol_cod         dText,
    rol_name        dText,
    asset           dAsset,
    created_at      dDateTime,
    updated_at      dDateTime,
    updated_by      dUser
  );
  COMMENT ON TABLE roles IS 'Roles de usuario para cada aplicación';
  COMMENT ON COLUMN roles.id IS 'Identificador único del rol';
  COMMENT ON COLUMN roles.aplication_id IS 'Identificador de la aplicación a la que pertenece';
  COMMENT ON COLUMN roles.rol_cod IS 'Código único del rol';
  COMMENT ON COLUMN roles.rol_name IS 'Nombre del rol';
  COMMENT ON COLUMN roles.asset IS 'Indica si el rol está activo';
  COMMENT ON COLUMN roles.created_at IS 'Fecha de creación del registro';
  COMMENT ON COLUMN roles.updated_at IS 'Fecha de última actualización';
  COMMENT ON COLUMN roles.updated_by IS 'Usuario que realizó la última actualización';
  
  CREATE TABLE rol_resource (
    id              bigserial PRIMARY KEY,
    rol_id          dFKey,
    resource_id     dFKey,
    can_read        dIs,
    can_create      dIs,
    can_edit        dIs,
    can_delete      dIs,
    is_menu         dIs,
    asset           dAsset,
    created_at      dDateTime,
    updated_at      dDateTime,
    updated_by      dUser
  );
  COMMENT ON TABLE rol_resource IS 'Relación entre roles y recursos con permisos específicos';
  COMMENT ON COLUMN rol_resource.id IS 'Identificador único de la relación rol-recurso';
  COMMENT ON COLUMN rol_resource.rol_id IS 'Identificador del rol';
  COMMENT ON COLUMN rol_resource.resource_id IS 'Identificador del recurso';
  COMMENT ON COLUMN rol_resource.can_read IS 'Permiso para leer el recurso';
  COMMENT ON COLUMN rol_resource.can_create IS 'Permiso para crear en el recurso';
  COMMENT ON COLUMN rol_resource.can_edit IS 'Permiso para editar el recurso';
  COMMENT ON COLUMN rol_resource.can_delete IS 'Permiso para eliminar en el recurso';
  COMMENT ON COLUMN rol_resource.is_menu IS 'Indica si aparece en el menú para este rol';
  COMMENT ON COLUMN rol_resource.asset IS 'Indica si la relación está activa';
  COMMENT ON COLUMN rol_resource.created_at IS 'Fecha de creación del registro';
  COMMENT ON COLUMN rol_resource.updated_at IS 'Fecha de última actualización';
  COMMENT ON COLUMN rol_resource.updated_by IS 'Usuario que realizó la última actualización';

  CREATE TABLE user_roles (
    id              bigserial PRIMARY KEY,
    rol_id          dFKey,
    user_id         dIdUser,
    asset           dAsset,
    created_at      dDateTime,
    updated_at      dDateTime,
    updated_by      dUser
  );
  COMMENT ON TABLE user_roles IS 'Relación entre usuarios y roles';
  COMMENT ON COLUMN user_roles.id IS 'Identificador único de la relación usuario-rol';
  COMMENT ON COLUMN user_roles.rol_id IS 'Identificador del rol';
  COMMENT ON COLUMN user_roles.user_id IS 'Identificador del usuario';
  COMMENT ON COLUMN user_roles.asset IS 'Indica si la relación está activa';
  COMMENT ON COLUMN user_roles.created_at IS 'Fecha de creación del registro';
  COMMENT ON COLUMN user_roles.updated_at IS 'Fecha de última actualización';
  COMMENT ON COLUMN user_roles.updated_by IS 'Usuario que realizó la última actualización';

  CREATE OR REPLACE VIEW vw_permiso AS
    SELECT DISTINCT --ROW_NUMBER () OVER (ORDER BY rec.id) id,
       rolrec.id,
       usu.email username,
       modu.aplication_id ,
       modu.in_order module_order,
       modu.module_name,
       modu.icon module_icon,
       rec.in_order resource_order,
       rec.title resource_name,
       rec.uri,
       rec.is_menu,
       rec.icono resource_icon,
       rolrec.can_read,
       rolrec.can_create,
       rolrec.can_edit,
       rolrec.can_delete
    FROM module  modu,
       resource  rec,
       roles      rol,
       rol_resource  rolrec,
       user_roles  usrrol,
       auth.users usu
   WHERE usrrol.rol_id = rol.id
     AND usrrol.user_id = usu.id
     AND rolrec.rol_id = rol.id
     AND rolrec.resource_id = rec.id
     AND rec.module_id = modu.id
     AND modu.asset
     AND rec.asset
     AND rol.asset
     AND rolrec.asset
     AND usrrol.asset
     --AND usu.asset
     AND rolrec.is_menu;
     --AND usu.id = current_setting('jwt.claims.user_id')::bigint;
  COMMENT ON VIEW vw_permiso IS 'Vista que muestra los permisos de menú para cada usuario';

commit;
