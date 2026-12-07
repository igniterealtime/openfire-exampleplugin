<%@ page
    import="org.jivesoftware.openfire.XMPPServer,
        org.igniterealtime.openfire.exampleplugin.ExamplePlugin,
        org.jivesoftware.util.ParamUtils,
        java.util.HashMap"
    errorPage="error.jsp"%>
<%@ page import="java.util.Map" %>

<%@ taglib uri="admin" prefix="admin" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt"%>

<%
    // Only a POST changes anything. Openfire checks the csrf field of POST requests before this page runs (see the
    // CSRF protection section of the plugin developer guide).
    final boolean save = "POST".equals( request.getMethod() ) && request.getParameter( "save" ) != null;

    final String exampleText = ParamUtils.getParameter( request, "exampletext" );

    final ExamplePlugin plugin = (ExamplePlugin) XMPPServer.getInstance().getPluginManager().getPluginByName( "Openfire Plugin Example" ).orElseThrow();

    final Map<String, String> errors = new HashMap<>();
    if ( save ) {
        if ( exampleText == null || exampleText.isEmpty() ) {
            errors.put( "exampleText", "" );
        }

        if ( errors.isEmpty() ) {
            response.sendRedirect( "exampleplugin-page.jsp?settingsSaved=true" );
            return;
        }
    }

    pageContext.setAttribute( "errors", errors );
    pageContext.setAttribute( "exampleText", exampleText );
%>

<html>
    <head>
        <title><fmt:message key="exampleplugin.title" /></title>
        <meta name="pageID" content="example-plugin-page"/>
    </head>
    <body>

    <admin:FlashMessage/>

    <c:choose>
        <c:when test="${not empty param.settingsSaved and empty errors}">
            <admin:infoBox type="success"><fmt:message key="exampleplugin.saved.success" /></admin:infoBox>
        </c:when>
        <c:otherwise>
            <c:forEach var="err" items="${errors}">
                <admin:infobox type="error">
                    <c:choose>
                        <c:when test="${err.key eq 'exampleText'}"><fmt:message key="exampleplugin.text.missing"/></c:when>
                        <c:otherwise>
                            <c:if test="${not empty err.value}">
                                <c:out value="${err.value}"/>
                            </c:if>
                            (<c:out value="${err.key}"/>)
                        </c:otherwise>
                    </c:choose>
                </admin:infobox>
            </c:forEach>
        </c:otherwise>
    </c:choose>

    <p><fmt:message key="exampleplugin.directions" /></p>

    <form action="exampleplugin-page.jsp?save" method="post">

        <fmt:message key="exampleplugin.options" var="boxtitle"/>
        <admin:contentBox title="${boxtitle}">

            <table cellpadding="3" cellspacing="0" border="0" width="100%">
                <tr>
                    <td width="5%" valign="top"><fmt:message key="exampleplugin.text_label" />:&nbsp;*</td>
                    <td width="95%"><textarea cols="120" rows="20" wrap="virtual" name="exampletext"><c:out value="${exampleText}"/></textarea></td>
                </tr>
                <tr>
                    <td colspan="2" style="padding-top: 10px"><input type="submit" value="<fmt:message key="exampleplugin.button.save" />"/></td>
                </tr>
            </table>

        </admin:contentBox>

        <span class="jive-description">
            * <fmt:message key="exampleplugin.required" />
        </span>

        <input type="hidden" name="csrf" value="<c:out value="${csrf}"/>">

    </form>

</body>
</html>